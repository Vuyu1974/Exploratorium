# Exploratorium

Web site generator for the [Concept-Lattice
Exploratorium](https://remo.cua.uam.mx/vis/Exploratorium/), a static
file web site. Contents is managed and provided by a [simple
database](docs/database-design.md) and a template system based on [Markdown
files](docs/master-markdowns.md) with a bespoke internal structure. After
cloning, all of the web site can be generated automatically by running
just one command.

## Quick Start

On Debian 12, install the packages listed in
[Installation](docs/installation.md), then:

```sh
scripts/init.sh                          # create the database and build the site
scripts/commands/http-server.command     # serve site/ at http://127.0.0.1:8080/
```

After editing the database or the master Markdown files, rebuild with
`scripts/build.sh`. To build a project other than the default
(`planetas`), set `PROJECT`, e.g. `PROJECT=«name» scripts/build.sh`.

## Working on a Project

Each site is a [project](docs/configuration.md#projects) in
`projects/«name»/`. All projects share the scripts in `scripts/`; you
choose the project with the `PROJECT` variable:

```sh
scripts/new_project.sh «name»           # create projects/«name»/ (-c copies the data too, -s picks the source project)
PROJECT=«name» scripts/init.sh          # create the database from its data.sql, then build the whole site
PROJECT=«name» scripts/build.sh         # rebuild the site after edits
PROJECT=«name» scripts/db_dump.sh       # save database changes back to projects/«name»/data.sql
PROJECT=«name» scripts/ods2db.sh        # optional: load the database from the project's .ods file
PROJECT=«name» scripts/deploy.sh        # upload the site
scripts/commands/http-server.command    # serve site/ at http://127.0.0.1:8080/
```

To work on one project for a whole session, run
`export PROJECT=«name»` once and drop the prefix.

The double-click files in `scripts/commands/` (`rebuild.command`,
`genpages.command`, `deploy.command`) can't take a `PROJECT` setting,
so they always build the default project. To change that default, edit
the `PROJECT=${PROJECT:-planetas}` line in
[`scripts/config.sh`](scripts/config.sh).

## Documentation

* [Installation](docs/installation.md)
* [Workflow](docs/workflow.md) and [execution dependencies](docs/workflow.md#execution-dependencies)
* [Usage and Configuration](docs/configuration.md), including [projects](docs/configuration.md#projects)
* [Top-level Operations](docs/top-level-operations.md): [init.sh](docs/top-level-operations.md#initsh), [build.sh](docs/top-level-operations.md#buildsh), [deploy.sh](docs/top-level-operations.md#deploysh)
* [Database Operations](docs/database-operations.md), including [importing from a spreadsheet](docs/database-operations.md#importing-data-from-a-spreadsheet)
* [Web Site Operations](docs/web-content.md)
* [Master Markdowns](docs/master-markdowns.md)
* [Diagram Editor](docs/diagram-editor.md)
* [Database Design](docs/database-design.md)

## License

See [LICENSE](LICENSE).
