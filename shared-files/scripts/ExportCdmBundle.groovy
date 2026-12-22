import java.nio.charset.StandardCharsets
import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.Paths
import java.nio.file.StandardCopyOption
import java.sql.Connection
import groovy.json.JsonOutput

/**
 * Writes the CDM bundle of one dataset (v002 export), and its report.
 *
 * The v001 export has Postgres write the files itself, with a server side COPY,
 * which needs pg_write_server_files and a Postgres that shares output_data with
 * NiFi. The reference node has neither, so in v002 the database only says what
 * to write (Database/7d_procedure_export_v002.sql) and this script writes it.
 * COPY ... TO STDOUT goes through the connection and needs nothing beyond SELECT.
 *
 * Run by an ExecuteScript in Dicom_timepoints_loop03_exec_proc, once the dataset
 * is ready. It rebuilds the output of the dataset itself first, as
 * transform_and_export_dataset_v001 does.
 *
 *   FlowFile attribute DatasetIdentifier   the dataset
 *   dynamic property output_directory      where the bundle goes (output_data/cdm)
 *   property Module Directory              the PostgreSQL JDBC driver
 *
 * Same files, same order and same guarantees as v001:
 *   0. CALL transform_dataset_for_export_v002, in the same transaction as 1 to 3,
 *      so its log rows carry the export's timestamp and the report counts them
 *   1. <dataset>__manifest.csv says in_progress before any other file changes
 *   2. one <dataset>__<table>.csv per table with rows; a table back to zero rows
 *      whose file is already there gets it rewritten down to its header
 *   3. the manifest says complete, with the rows of every table
 *   4. <dataset>__report.md; if it fails the bundle stands and a WARN is logged
 * Steps 0 to 3 are one REPEATABLE READ transaction, so the manifest counts the rows
 * the files hold and both carry the same exported_at.
 *
 * Every file is written next to its final name and moved over it, so a reader
 * never sees half a file. The move also replaces a file left by the v001 export,
 * which belongs to the postgres user and could not be overwritten in place.
 */

def flowFile = session.get()
if (!flowFile) return

String datasetId = flowFile.getAttribute('DatasetIdentifier')
// ExecuteScript binds each dynamic property to a variable of the same name
String outputDir = binding.hasVariable('output_directory') ?
        output_directory.evaluateAttributeExpressions(flowFile).value : null

if (!datasetId || !(datasetId ==~ /^[A-Za-z0-9_-]{1,150}$/)) {
    log.error("ExportCdmBundle: dataset id '${datasetId}' is not a plain identifier, nothing exported")
    session.transfer(flowFile, REL_FAILURE)
    return
}
if (!outputDir) {
    log.error("ExportCdmBundle: the output_directory property is not set, dataset ${datasetId} not exported")
    session.transfer(flowFile, REL_FAILURE)
    return
}

Path dir = Paths.get(outputDir)
// ETL_HOME ends in a slash, so the property arrives as ...ETL-files//output_data/cdm;
// the parsed path drops the doubled slash, and the log message takes it from there
outputDir = dir.toString()

// ------------------------------------------------------------------ helpers

// The driver comes from Module Directory, so it lives in a class loader of its
// own and DriverManager would not offer it: ask the driver directly, as
// ProvenanceToProcessLog.groovy does
def openConnection = {
    def url = "jdbc:postgresql://${System.getenv('SHARED_DB_HOST')}:" +
              "${System.getenv('SHARED_DB_PORT') ?: '5432'}/${System.getenv('SHARED_DB_NAME')}"
    def driver = Class.forName('org.postgresql.Driver').getDeclaredConstructor().newInstance()
    def credentials = new Properties()
    credentials.setProperty('user', System.getenv('SHARED_DB_USERNAME') ?: '')
    credentials.setProperty('password', System.getenv('SHARED_DB_PASSWORD') ?: '')
    def c = driver.connect(url.toString(), credentials)
    if (c == null) throw new IllegalStateException("the PostgreSQL driver did not accept ${url}")
    c
}

// Runs a COPY ... TO STDOUT built by the database and moves its output over the file
def copyToFile = { Connection c, String copySql, Path target ->
    Path tmp = target.resolveSibling(target.fileName.toString() + '.tmp')
    def copyApi = c.unwrap(Class.forName('org.postgresql.PGConnection')).copyAPI
    long rows
    Files.newOutputStream(tmp).withCloseable { out -> rows = copyApi.copyOut(copySql, out) }
    Files.move(tmp, target, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE)
    rows
}

def scalar = { Connection c, String sql, List params ->
    def st = c.prepareStatement(sql)
    try {
        params.eachWithIndex { p, i -> st.setObject(i + 1, p) }
        def rs = st.executeQuery()
        rs.next() ? rs.getObject(1) : null
    } finally {
        st.close()
    }
}

def call = { Connection c, String sql, List params ->
    def st = c.prepareStatement(sql)
    try {
        params.eachWithIndex { p, i -> st.setObject(i + 1, p) }
        st.execute()
    } finally {
        st.close()
    }
}

// The first line of a file as v001 read it: first 8192 bytes, up to the newline
def firstLine = { Path p ->
    byte[] head = new byte[8192]
    int n = Files.newInputStream(p).withCloseable { it.read(head) }
    String text = n > 0 ? new String(head, 0, n, StandardCharsets.UTF_8) : ''
    int nl = text.indexOf('\n')
    nl >= 0 ? text.substring(0, nl) : text
}

def datasetCsvFiles = {
    Files.list(dir).withCloseable { s ->
        s.map { it.fileName.toString() }
         .filter { it.startsWith(datasetId + '__') && it.endsWith('.csv') }
         .collect(java.util.stream.Collectors.toList()) as List<String>
    }
}

// COPY in text format, which v001 wrote the report with, escapes these and
// writes \N for a NULL: kept so a v001 and a v002 report are the same bytes
def copyTextLine = { String line ->
    line == null ? '\\N' :
        line.replace('\\', '\\\\').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t')
}

// ------------------------------------------------------------------- export

Connection conn = null
long totalRows = 0
int tables = 0
try {
    Files.createDirectories(dir)
    conn = openConnection()
    conn.autoCommit = false
    conn.transactionIsolation = Connection.TRANSACTION_REPEATABLE_READ

    Path manifest = dir.resolve(datasetId + '__manifest.csv')

    // 0. transform, in this same transaction as v001 does it: its log rows then share
    //    the now() of the export, which is how the report finds this run, and a failed
    //    export takes the transform back with it
    call(conn, 'CALL eucaim_etl_aux.transform_dataset_for_export_v002(?)', [datasetId])

    // 1. in progress before a single file changes; now() is the same value for
    //    the whole transaction, so both manifests carry one exported_at
    copyToFile(conn, scalar(conn, 'SELECT eucaim_etl_aux.export_manifest_copy_v002(?, now(), false)', [datasetId]) as String, manifest)

    // what this dataset already has on disk, so a table back to zero rows can be
    // emptied instead of left holding the rows of the previous run
    Set<String> existing = datasetCsvFiles() as Set

    // 2. one file per table
    def st = conn.prepareStatement(
        'SELECT cdm_table, file_name, row_count, copy_sql FROM eucaim_etl_aux.export_inventory_v002(?)')
    st.setString(1, datasetId)
    def rs = st.executeQuery()
    def inventory = []
    while (rs.next()) {
        inventory << [table: rs.getString(1), file: rs.getString(2), rows: rs.getLong(3), sql: rs.getString(4)]
    }
    st.close()

    inventory.each { t ->
        if (t.rows > 0 || existing.contains(t.file)) {
            copyToFile(conn, t.sql as String, dir.resolve(t.file as String))
        }
        totalRows += t.rows as long
        tables++
    }

    // 3. complete
    copyToFile(conn, scalar(conn, 'SELECT eucaim_etl_aux.export_manifest_copy_v002(?, now(), true)', [datasetId]) as String, manifest)

    call(conn, 'CALL eucaim_etl_aux.export_dataset_log_v002(?, ?, ?, ?)',
         [datasetId, totalRows, tables, outputDir])
    conn.commit()
    log.info("ExportCdmBundle: dataset ${datasetId}, ${totalRows} rows over ${tables} CDM tables written to ${outputDir}")
} catch (Exception e) {
    try { conn?.rollback() } catch (Exception ignored) { }
    try { conn?.close() } catch (Exception ignored) { }
    log.error("ExportCdmBundle: the CDM bundle of ${datasetId} could not be written, " +
              "its manifest is left as in_progress: ${e.class.simpleName}: ${e.message}", e)
    flowFile = session.putAttribute(flowFile, 'log_message',
        "CDM bundle export failed: ${e.class.simpleName}: ${e.message}".toString().take(1000))
    session.transfer(flowFile, REL_FAILURE)
    return
}

// ------------------------------------------------------------------- report

try {
    // what the export left on disk, read back as the v001 report read it
    Path manifest = dir.resolve(datasetId + '__manifest.csv')
    // third field of the second line, as split_part did in v001; left out (null)
    // when there is no manifest at all, which the report calls 'no manifest'
    String manifestStatus = null
    if (Files.exists(manifest)) {
        def lines = new String(Files.readAllBytes(manifest), StandardCharsets.UTF_8).split('\n', -1) as List
        def fields = lines.size() > 1 ? (lines[1].split(',', -1) as List) : []
        manifestStatus = fields.size() > 2 ? fields[2] : ''
    }
    def files = [:]
    datasetCsvFiles().each { f -> files[f] = firstLine(dir.resolve(f)) }
    String bundle = JsonOutput.toJson([manifest_status: manifestStatus, files: files])

    // a SETOF text function names its column after itself, hence the alias
    def st = conn.prepareStatement(
            'SELECT t.line FROM eucaim_etl_aux.report_dataset_lines_v002(?, ?::jsonb) AS t(line)')
    st.setString(1, datasetId)
    st.setString(2, bundle)
    def rs = st.executeQuery()
    def report = new StringBuilder()
    while (rs.next()) report.append(copyTextLine(rs.getString(1))).append('\n')
    st.close()

    Path target = dir.resolve(datasetId + '__report.md')
    Path tmp = target.resolveSibling(target.fileName.toString() + '.tmp')
    Files.write(tmp, report.toString().getBytes(StandardCharsets.UTF_8))
    Files.move(tmp, target, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE)
    conn.commit()
} catch (Exception e) {
    // the bundle is the deliverable and it is already complete: losing its report
    // is logged, not turned into a failure of the export
    try { conn.rollback() } catch (Exception ignored) { }
    log.warn("ExportCdmBundle: the report of ${datasetId} could not be written: ${e.class.simpleName}: ${e.message}", e)
    try {
        call(conn, 'CALL eucaim_etl_aux.report_dataset_failed_v002(?, ?)',
             [datasetId, "${e.class.simpleName}: ${e.message}".toString()])
        conn.commit()
    } catch (Exception logFailure) {
        log.error("ExportCdmBundle: could not record the report failure in ProcessLog: ${logFailure.message}")
    }
} finally {
    try { conn.close() } catch (Exception ignored) { }
}

flowFile = session.putAllAttributes(flowFile, [
    'cdm_export.version': 'v002',
    'cdm_export.rows'   : String.valueOf(totalRows),
    'cdm_export.tables' : String.valueOf(tables),
])
session.transfer(flowFile, REL_SUCCESS)
