# Usage

The Exploratorium comes with a series of scripts that perform the
different transformation stages of the workflow. They are located in
the [scripts directory](../scripts), inside of which there is a [commands
directory](../scripts/commands) which contains the most common operations
and are meant to be executed from a file manager by double-clicking
(this functionality has been tested on macOS Finder and does not work
with GNOME Files v.43 where the best you can do is select an option by
right-clicking the .command file or installing and configuring
something like the [Command Menu
extension](https://extensions.gnome.org/extension/4850/command-menu/),
so YMMV).


## Generalities

All scripts auto-discover the location of the project directory by
assuming it to be the parent of the program's location, and they are
working-directory agnostic, meaning they can be executed from any
location and they will always act by default on the project of which
they are a part (unless `SCRIPTDIR` or `PROJECTDIR` is overriden, see
the following section).

### Projects

Everything that is specific to one site lives in a project directory,
`projects/«name»/`, so several sites can share the same scripts,
templates and generic styles. The project to build is selected with
the `PROJECT` variable, which [`scripts/config.sh`](../scripts/config.sh)
sets to `planetas` by default; it can be overridden for a single run:

```sh
$ PROJECT=planetas scripts/build.sh
```

A project directory can contain:

| File                                     | Required | Purpose                                                                                                                                          |
|------------------------------------------|----------|--------------------------------------------------------------------------------------------------------------------------------------------------|
| `config.sh`                              | yes      | The project's settings (`DIAGRAMSUBDIR`, `DIAGRAM_FILTERS`, `DEPLOY_HOST`…). Sourced after `scripts/config.sh` has selected the project          |
| `master-«lang».md`                       | yes      | The [master Markdown files](master-markdowns.md#master-markdowns), one per language in the database                                                                 |
| `data.sql`                               | yes      | The project's data as SQL insert statements, loaded by [db_init.sh](database-operations.md#db_initsh) and written by [db_dump.sh](database-operations.md#db_dumpsh)                         |
| `«any name».ods`                         | no       | The spreadsheet the data is maintained in (e.g. `data.ods`); default input of `ods2db.sh` when it is the project's only `.ods` file             |
| `project.css`                            | no       | Styles for this project only (attribute class colours, label fonts…). Copied to `$SITEDIR/project.css`, which every page loads after `style.css` |
| `images/`                                | no       | Images used by this project's pages, copied into `$SITEDIR/images/`                                                                              |
| `diagrams/«lang»/«context»/config.js`    | no       | Each [diagram's](master-markdowns.md#diagram-pages) configuration, copied into its directory under `DIAGRAMDIR`                                                     |
| `diagrams/«lang»/«context»/pos.json`     | no       | Each diagram's node positions, copied the same way                                                                                               |

To start a new project, run `scripts/new_project.sh «name»`. It
copies the master files of an existing project (`planetas` unless
`-s «source»` is given), moving their diagram links to `«name»/`, and
prints the steps to add its data. With `-c` it also copies the
source's data, styles and diagram files, giving a complete project
that builds right away with `PROJECT=«name» scripts/init.sh`.

The shared parts are the scripts, the templates in [`tt`](../tt), the
database schema in `db/ddl.sql` and the [`static`](../static) directory,
which holds the generic [`style.css`](../static/style.css), the
diagram viewer [`lib/reticulo.js`](../static/lib/reticulo.js),
`lib/mathjax-config.js`, `favicon.ico` and the shared `images/`. Edit
these in `static/`: the build copies every file there to the same path
under `$SITEDIR`, so the copies in `site/` are generated (and ignored
by git) and are restored even if `site/` is emptied.

The build copies the project's files and those in `static/` into the
site every time it runs (see `install_static_files` and
`install_project_files` in `scripts/common.sh`). A file in the site
that is newer than its source, such as a `pos.json` you edited in
place, is kept and reported: copy it back to its source to make the
change permanent. The generated diagram files and the
copied ones are ignored by git, so switching `PROJECT` and rebuilding
swaps the whole site.

#### Label fonts

`project.css` can change the font of the diagram labels through CSS
variables; the diagram viewer spaces stacked labels to match:

```css
:root {
	--label-font-size: 18px;            /* all labels (default 24px) */
	--label-font-family: Georgia, serif;
	--attribute-label-font-size: 16px;  /* only attribute labels */
	--object-label-font-size: 20px;     /* only object labels */
}
```

The `LABELS_HEIGHT` value in each diagram's `config.js` is tuned for
24px and is scaled by the actual font size. Set
`ATTRIBUTES_LABELS_HEIGHT` or `OBJECTS_LABELS_HEIGHT` in `config.js`
to fix the spacing explicitly instead.

Without `PROJECT` the scripts fall back to the earlier single-project
layout: master files in `tt/` and data in `db/data.sql`.

### Configuration and Overriding

The following environment variables can be set to customize the
transformation process:

| Name               | Default                         | Purpose                                                                                                                                                    |
|--------------------|---------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `CONFIGFILE`       | `$SCRIPTDIR/config.sh`          | Configuration override by means of a sourced shell script. If the default config file is not found, it is not sourced                                      |
| `PROJECT`          | ` ` (no value)                  | Name of the [project](#projects) to build; `scripts/config.sh` sets it to `planetas`. No value selects the old single-project layout                      |
| `PROJECT_HOME`     | `$PROJECTDIR/projects/$PROJECT` | Location of the project directory. Its `config.sh` is sourced after `CONFIGFILE` selected the project                                                      |
| `SCRIPTDIR`        | `$(dirname "$0")`               | Location of the script being invoked                                                                                                                       |
| `PROJECTDIR`       | `$SCRIPTDIR/..`                 | Location of the project's main directory                                                                                                                   |
| `DBDIR`            | `$PROJECTDIR/db`                | Location of the project's files related to the database, such as initialization SQL and data dumps, and in the case of SQLite, the database binary file    |
| `SITEDIR`          | `$PROJECTDIR/site`              | Location of the web site's files. This is the DocumentRoot for a local web server and what is deployed to production                                       |
| `TTDIR`            | `$PROJECTDIR/tt`                | Location of the page templates                                                                                                                             |
| `STATICDIR`        | `$PROJECTDIR/static`            | Shared files copied into `$SITEDIR` on every build (`style.css`, `favicon.ico`, `images/`, `lib/*.js`)                                                  |
| `DIAGRAMSUBDIR`    | `theories`                      | If `DIAGRAMDIR` is not overriden, sets the sub-directory under `$SITEDIR` where diagram files will be put                                                  |
| `DIAGRAMDIR`       | `$SITEDIR/$DIAGRAMSUBDIR/%s/%s` | Location where the diagram files will be put. First `%s` is replaced by the language code, and the second by the context code                              |
| `DIAGRAM_FILTERS`  | ` ` (no value)                  | Filters (grep regexps) separated by space selecting which diagrams will be worked on. No value selects all of them. See [gen_lattices.sh](web-content.md#gen_latticessh) |
| `DEFAULT_DBDSN`    | `$DBDIR/exploratorium.db`       | Data store name for the database connection. DBI notation, or just the file name of an SQLite database file                                                |
| `MASTERDIR`        | `$PROJECT_HOME`                 | Location of the [master Markdown files](master-markdowns.md#master-markdowns). `$TTDIR` when there is no project                                                             |
| `MASTER_NAME`      | `master-%s.md`                  | Name scheme for the master Markdown files found in `MASTERDIR`. `%s` is replaced by the language code (i.e. `en` or `es`)                                 |
| `DATA_SQL`         | `$PROJECT_HOME/data.sql`        | The data as SQL statements, loaded by `db_init.sh` and written by `db_dump.sh`. `$DBDIR/data.sql` when there is no project                                |
| `DATA_ODS`         | the only `$PROJECT_HOME/*.ods`  | Default input spreadsheet of `ods2db.sh`: the project's only `.ods` file, whatever its name. No value when there are none, several, or no project         |
| `DEPLOY_HOST`      | `remo`                          | SSH Host where deployment is to connect to transfer the files of the web site. See [deploy.sh](top-level-operations.md#deploysh)                                                  |
| `DEPLOY_REMOTEDIR` | `Exploratorium`                 | Path inside the deployment host where the web site files will reside. See [deploy.sh](top-level-operations.md#deploysh)                                                           |

`DEFAULT_DBDSN` can point to a file, which selects SQLite as the
database engine. DBI notation is supported for future-proofing when
the string is prefixed with `DBI:`, as per usual. If credentials are
needed, an external method such as
[pgpass](https://www.postgresql.org/docs/current/libpq-pgpass.html) is
recommended. For programs that require a connection string (a DSN) as
a parameter, `DEFAULT_DBDSN` will be taken if none is provided.

If a configuration file is found where `CONFIGFILE` points it will be
sourced and the values of the environment variables set there will
override the default values. Only when `CONFIGFILE` is using its
default value will the sourcing be ommited if the file is not
found. Otherwise, an error will be produced. 

> ℹ️*Note: the configuration file is sourced **twice**: once before, and
> once after the configuration globals are set. Complex commands
> within this file are discouraged. The same goes for the project's
> `config.sh`, which is sourced before `CONFIGFILE`'s second pass, so
> the general configuration file has the last word.*

Example `scripts/config.sh` file:

```sh
PROJECT=${PROJECT:-planetas}
SITEDIR=$PROJECTDIR/test-site
```

This selects the `planetas` project (unless `PROJECT` is set in the
environment) and makes `SITEDIR` derive its location from
`PROJECTDIR`'s default value. Settings that belong to the project,
such as `DIAGRAMSUBDIR=planetas`, go in `projects/planetas/config.sh`.
All other variables will take their normal default values. Since the
configuration file is in the default location, it will provoke the
overrides automatically.

Of course, you can set or export these variables at the shell level,
for a one-off case and it's the only reliable way to indicate an
alternate configuration file location:

```sh
$ CONFIGFILE=/tmp/new-config.sh scripts/init.sh
```

or if you are using a configuration file for a whole session:

```sh
$ export CONFIGFILE=$HOME/.my-exploratorium-config.sh
$ scripts/gen_diagram_catalogs.sh
$ scripts/gen_lattices.sh
```
