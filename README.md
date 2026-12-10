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
