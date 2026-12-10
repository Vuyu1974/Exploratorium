# Workflow

The following is a graph of the main workflow. Trapezoids represent
files found in this GIT repo, most of which are input files. Skewed
boxes represent files resulting from the output of a process. Rounded
boxes represent user-facing applications that manipulate data.
Hexagons represent external resources loaded from a CDN. Normal gray
boxes represent a processor. Texts in italics indicate the location of
a file or the processor script/executable. `«DIAGRAMSUBDIR»` is set
by each [project](configuration.md#projects) (e.g. `planetas` or
`theories`).

```mermaid
flowchart TD
    ODS[\"Spreadsheet (optional)<br/><i>projects/*/*.ods</i>"/] --> ODB["ODS Importer<br/><i>scripts/ods2db.sh</i>"]
    ODB --> DB
    SQL[\"SQL Files<br/><i>db/ddl.sql, projects/*/data.sql</i>"/] <--> DBP
    subgraph DBP["<b>Database Processor</b>"]
        DBI["DB Init<br/><i>scripts/db_init.sh</i>"]
        DBD["DB Dumper<br/><i>scripts/db_dump.sh</i>"]
    end
    DBP <--> DB[("Database<br/><i>SQLite: db/exploratorium.db<br/>or PostgreSQL</i>")]
    DB --> FCA
    DB -- languages --> TTP
    DBC(["DB Editor<br/><i>SQLiteStudio<br/>or pgModeler</i>"]) <--> DB
    subgraph TTP["<b>Template Processor</b>"]
        TTGen["Generator<br/><i>scripts/gen_pages.sh</i>"]
        MD[\"Master Markdown Files<br/><i>projects/*/master-*.md</i>"/] -- Web Content --> TTGen
        TT[\"Template Files<br/><i>tt/*.tt</i>"/] -- HTML Structure --> TTGen
    end
    subgraph FCA["<b>FCA Processor</b>"]
        direction TB
        subgraph FG["Generator"]
            G["Lattice JSON Generator<br/><i>scripts/gen_lattices.sh</i>"]
            G2["CSV Catalogs Generator<br/><i>scripts/gen_diagram_catalogs.sh</i>"]
        end
        CX["Conexp<br/><i>bin/conexp-1.3/*.jar</i>"]
        G -- contexts --> CX
        CX -- lattices --> G
    end
    subgraph SITE["<b>Web Site</b>"]
        direction LR
        ED(["Diagram Viewer / Editor"])
        subgraph DAT["Diagram Data Files"]
            LJ[/"Lattice JSON<br/><i>site/«DIAGRAMSUBDIR»/{en,es}/*/lattice.json</i>"/]
            CSV[/"CSV Catalogs<br/><i>site/«DIAGRAMSUBDIR»/{en,es}/*/*.csv</i>"/]
            LPJ[\"Node Positions and Diagram Config<br/><i>projects/*/diagrams/{en,es}/*/{pos.json,config.js}</i>"/]
        end
        subgraph LIB["Javascript Libraries"]
            D3{{"d3 v7<br/><i>jsDelivr CDN</i>"}}
            MJ{{"MathJax 2.7<br/><i>jsDelivr CDN</i>"}}
            BS{{"Bootstrap 5<br/><i>jsDelivr CDN</i>"}}
        end
        subgraph RES["Resources"]
            HTML[/"HTML docs<br/><i>site/*.html</i>"/]
            CSS[\"CSS<br/><i>static/style.css, projects/*/project.css</i>"/]
            I[\"Images<br/><i>static/images/*, projects/*/images/*</i>"/]
            JS[\"Javascript<br/><i>static/lib/*.js</i>"/]
        end
        ED <--> LPJ
    end
    FCA -- "Lattice<br/>JSON & CSV" --> SITE
    TTP -- HTML docs --> SITE
    SITE --> DEP
    DEP["<b>Deployer</b><br/><i>scripts/deploy.sh</i>"]
    DEP -- "Web Site,<br/>ssh + rsync" --> SRV["<b>Web Server</b>"]
```

## Execution dependencies

The whole of the project is meant to be totally or partially rebuilt
using just one command without user intervention. To understand the
execution chain, examine the following dependency tree:

```mermaid
flowchart TD
    init(["init.sh"]) --> db_init(["db_init.sh"])
    init ---> build(["build.sh"])
    build --> gen_lattices["gen_lattices.sh"]
    build --> gen_pages["gen_pages.sh"]
    build --> gen_diagram_catalogs["gen_diagram_catalogs.sh"]
    db_dump(["db_dump.sh"]) ---> db_dump_ddl["db_dump_ddl.sh"]
    db_dump ---> db_dump_data["db_dump_data.sh"]
    gen_lattice["gen_lattice.sh"] --> gen_lattice_pl["gen_lattice.pl"]
    gen_lattices --> db_dump_data
    gen_lattices --> gen_lattice
    gen_pages --> gen_pages_pl["gen_pages.pl"]
    gen_pages --> gen_gravitytree["gen_gravitytree.sh"]
    ods2db(["ods2db.sh"]) --> ods2csv["ods2csv.sh"]
    ods2db --> csv2sql["csv2sql.sh"]
    ods2csv --> xlsx2csv["xlsx2csv.pl"]
    deploy(["deploy.sh"])
    new_project(["new_project.sh"])
```

All of the above programs reside in the [scripts
directory](../scripts). Scripts in rounded boxes are top-level programs
intended to be invoked by users.
