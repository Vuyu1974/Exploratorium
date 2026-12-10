# Database Operations

The chosen format for the database schema and data control in the git
repo is as SQL statemets. After the repository is cloned from git, the
database is not ready to be worked on: it must be restored from the
SQL scripts.

Conversely, a dump should be performed to convert the database to
plain-text SQL statement scripts for changes to be commited. SQL
output from the dump scripts is what is to be commited to the
repository, where it is easier to keep track of the changes, instead
of pushing binary files which are unnatural for git to manage.

## Database Workflow

Here is a state diagram with the expected steps relative to working on
changes to the database:

```mermaid
stateDiagram-v2
    direction TB
    db_init : db_init.sh
    build : build.sh
    db_dump : db_dump.sh
    [*] --> db_init
    note right of db_init
        Regenerate DB
        from SQL files
        if necessary
    end note
    edit : Edit Database<br/>(SQLite Studio)
    db_init --> edit
    edit --> build
    test : Test Local Website
    note right of test
        Run scripts/commands/http-server.command
        to start a local web server for testing
    end note
    build --> test
    test --> edit
    test --> db_dump
    gitcommit : git commit
    db_dump --> gitcommit
    note left of db_dump
        Satisfied with changes,
        convert back to SQL
    end note
    gitpush : git push
    gitcommit --> gitpush
    gitcommit --> outside
    outside : Changes Pushed?<br/>(collaborator)
    gitpush --> outside
    gitpull : git pull
    state if_outside <<choice>>
    outside --> if_outside
    if_outside --> gitpull : yes
    if_outside --> edit : no
    gitpull --> db_init
```

### Elaboration

* [db_init.sh](#db_initsh) should only be run if the database is not
  in place or if the data in the SQL files supercedes the one in the
  database. If there is work in the database pending to be dumped to
  SQL, this step should be skipped.
* Proceed to edit the database. In the future, there should be a
  [CRUD](https://en.wikipedia.org/wiki/Create,_read,_update_and_delete)
  application so that the database is not edited "by hand". For
  SQLite-based projects, we are using
  [SQLiteStudio](https://sqlitestudio.pl/).
* Run [build.sh](top-level-operations.md#buildsh) (or double-click
  [rebuild.command](../scripts/commands/rebuild.command)) to regenerate
  the diagram CSV catalogs and/or the lattice JSON files as needed.
* Open the local website with your web browser and check the
  results. If the local web server is not up, firstly run
  [http-server.command](../scripts/commands/http-server.command) and
  leave it there. The local server will show the access URL on the
  terminal, which should typically be <http://127.0.0.1:8080/>.
* Review your changes and go back to the database editor if more work
  needs to be done.
* If you are satisfied with the results, it's time to commit the
  canges to the git repository. Since the database is not directly
  stored on git and we are instead using SQL dumps for source control,
  run [db_dump.sh](#db_dumpsh) to export the database with the new
  data onto the SQL files.
* Proceed to commit and optionally push to git.
* If someone else has pushed changes to the SQL files, you will need
  to do a git pull, review the changes and then regenerate the
  database by running [db_init.sh](#db_initsh) once again. This should not
  be a problem since you have already exported your own changes to the
  SQL files and reviewed any changes brought from the git pull.
  
## Database Command Reference

### db_init.sh

Take the SQL statements stored in `$DBDIR/ddl.sql` (SQL statements to
build the database schema) and `$DATA_SQL` (data dumped as SQL
insert statements, `data.sql` in the [project directory](configuration.md#projects)) and use them to set up a new database.

In the case of SQLite, if the database file already exists, it is
forcefully renamed to its original name plus `.bak` as an additional
suffix to avoid an irrecoverable loss of information in case there are
uncommited changes in the binary that haven't been dumped.

For DBMSes, a dump may be performed, then the database would be
dropped and recreated if possible, but this has its own caveats as
many DBs cannot be dropped if any client is connected to it.

Invocation:

`db_init.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

### db_dump.sh

Dump both the [schema of the database](#db_dump_ddlsh) and [its
data](#db_dump_datash) and store them as SQL statements in
`$DBDIR/ddl.sql` and `$DATA_SQL` respectively.

Invocation:

`db_dump.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

### db_dump_ddl.sh

Perform a dump of the schema of the database and send it to standard
output. [`pg_format`](https://sqlformat.darold.net/) is used as a base
to beautify the output.

Invocation:

`db_dump_ddl.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

### db_dump_data.sh

Dump the data from all of the tables and send them as INSERT SQL
statements to standard output.

Invocation:

`db_dump_data.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

### Importing Data from a Spreadsheet

Instead of editing the database directly, a project's data can be
maintained in an OpenDocument spreadsheet (`.ods`) kept in the
[project directory](configuration.md#projects): catalog sheets named
`cat_«table»` hold the rows of each table, and each context is a sheet
with the object-attribute matrix whose first row starts with
`Context:` followed by the context ID. [ods2db.sh](#ods2dbsh) builds a new SQLite database from it,
after which you continue with [build.sh](top-level-operations.md#buildsh)
and, to keep the result in git, [db_dump.sh](#db_dumpsh). This is
optional and requires the `libspreadsheet-read-perl` and
`libspreadsheet-readsxc-perl` packages (see
[Installation](installation.md#observations)).

### ods2db.sh

Convert a spreadsheet to CSV files ([ods2csv.sh](#ods2csvsh)), turn
them into SQL insert statements ([csv2sql.sh](#csv2sqlsh)) and load
them, together with the schema in `$DBDIR/ddl.sql`, into a new SQLite
database. The existing database is not overwritten unless `-f` is
given.

Invocation:

`ods2db.sh [-f] [«file.ods» [«file.db»]]`

* `-f`: force overwriting the output database.
* `«file.ods»`: input spreadsheet. Default:
  [`DATA_ODS`](configuration.md#configuration-and-overriding), the
  project's only `.ods` file. If the project has several, set
  `DATA_ODS` in its `config.sh` or name the file.
* `«file.db»`: output SQLite file. Default:
  [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

### ods2csv.sh

Write every sheet of a spreadsheet as a pipe-separated CSV file
(`.psv`) into a directory,
using [xlsx2csv.pl](#xlsx2csvpl).

Invocation:

`ods2csv.sh «file.ods» «outdir»`

### csv2sql.sh

Read the files produced by [ods2csv.sh](#ods2csvsh) and send the
corresponding INSERT SQL statements to standard output, deriving the
`object_context`, `attribute_context` and `object_attribute` rows from
the context matrices. Columns
without a header name (e.g. spacer columns in the spreadsheet) are
ignored.

Invocation:

`csv2sql.sh «directory»`

### xlsx2csv.pl

A copy of the `xlsx2csv` script from
[Spreadsheet-Read](https://github.com/Tux/Spreadsheet-Read/blob/master/scripts/xlsx2csv)
by H.M. Brand, which converts the supported spreadsheet formats to
CSV. Run `xlsx2csv.pl` without arguments to see its options.
