# Web Site Operations

From the content creator's perspective, to render the web site's pages
and diagrams we have two main inputs: master Markdown files and the
database. For the webmaster, the template files affect the markup and
structure of the pages and of course there are CSS files, images and
Javascript sources to maintain.

The content creator needs only to invoke [build.sh](top-level-operations.md#buildsh) to
regenerate the web pages automatically after work has been done either
on the database or the master markdowns.

## Web Content Workflow

Here is a state diagram with the expected steps for working on web
content:

```mermaid
stateDiagram-v2
    direction TB
    build : build.sh
    [*] --> build
    build --> test
    test : View/Reload Local Website
    edit : Edit Master<br/>Markdowns
    edit --> build
    test --> edit
    test --> editl
    editl : Edit geometries with<br/>Diagram Editor
    editl --> copypos
    copypos : Copy/Paste geometries to<br/>pos.json and/or config.js
    copypos --> test
    test --> gitcommit
    gitcommit : git commit
    note left of gitcommit
        Having completed a change,
        send to git before proceeding
        to another change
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
    if_outside --> build : no
    gitpull --> build
```

### Elaboration

* After running [build.sh](top-level-operations.md#buildsh) open the local website with your
  web browser and check the results. If the local web server is not
  up, firstly run
  [http-server.command](../scripts/commands/http-server.command) and
  leave it there. The local server will show the access URL on the
  terminal, which should typically be <http://127.0.0.1:8080/>.

From here you can proceed to either:

* Work on the content of the site
  * Using a text editor, edit the master Markdown file for the desired
    language. A text editor capable of validating and previewing
    Markdown formatting is recommended.

or

* Visit a diagram page to enter editor mode and work on the diagram
  nodes positioning.
  * The editor button will only be available if the page is visited
    through address `127.0.0.1`.
  * After altering the node positions proceed to generate the positional
    JSON code, select the "Copy" button and using a text editor replace
    the content of the corresponding `pos.json` file in
    `projects/«name»/diagrams/` with what has been copied.
  * After the modifying the size and offset of the diagram, copy the
    corresponding value and using a text editor open the corresponding
    `config.js` and replace the value of the `VIEWBOX` parameter.

* Run [build.sh](top-level-operations.md#buildsh) and review your changes. 
* If you are satisfied with the results, it's time to commit the
  canges to the git repository and optionally git push to upload the
  changes to the upstream repository (github).
* If someone else has pushed changes to the upstream repo, you will
  need to do a git pull, review the changes and then regenerate the
  site by running [build.sh](top-level-operations.md#buildsh) once again.


## Web Content Command Reference

All of the following programs are automatically called by
[`build.sh`](top-level-operations.md#buildsh) and are not top-level, so they need not be
called directly by the content creator, but for development purposes
or for a more fine-grained control of the generation process.

Check the [execution dependencies tree](workflow.md#execution-dependencies) to
visualize which scripts call which.

### gen_diagram_catalogs.sh

Generate from the database the diagram catalogs (`attr_desc.csv`,
`attr_class_desc.csv` and `obj_desc.csv`, see [Diagram Pages](master-markdowns.md#diagram-pages)) for all of
the contexts, or those selected by `DIAGRAM_FILTERS`.

Invocation:

`gen_diagram_catalogs.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).
* [`DIAGRAM_FILTERS`](configuration.md#configuration-and-overriding) environtment
  variable selects which diagrams/contexts to work on.
* [`DIAGRAMDIR`](configuration.md#configuration-and-overriding) environtment variable
  determines the directory where catalog files will be put.

### gen_lattices.sh

Generate from the database the `lattice.json` file (see [Diagram
Pages](master-markdowns.md#diagram-pages)) corresponding to every context, or those
selected by `DIAGRAM_FILTERS`. Internally calls
[`gen_lattice.sh`](#gen_latticesh) for each selected context.

Since calling Conexp to perform the FCA processing has some overhead,
only those contexts whose data changed in the database since the last
execution are actually processed. This is done by generating a
temporary dump using [`db_dump_data.sh`](database-operations.md#db_dump_datash) and
comparing that to the last one generated to see which contexts present
changes. These temporary dumps are put in `DBDIR`, and removing them
forces all of the selected context lattices to be reanalized. Use the
optional `-f` argument to directly perform the generation without any
checks.

Invocation:

`gen_lattices.sh [-f] [«DSN»]`

* `-f`: optional flag that forces the regeneration of all of the 
  `lattice.json` files.
* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).
* [`DIAGRAM_FILTERS`](configuration.md#configuration-and-overriding) environtment
  variable selects which diagrams/contexts to work on.
* [`DIAGRAMDIR`](configuration.md#configuration-and-overriding) environtment variable
  determines the directory where each `lattice.json` file will be put.

### gen_lattice.sh

A wrapper script that prepares the environment for Conexp to be called
and then calls the actual generating script, either be the Perl
version or a Wolframscript version that was coded as a technology
demonstrator but was superceded by the Perl version as it runs faster
and it's easier to set up.

Invocation:

See [`gen_lattice.pl` Invocation](#gen_latticepl)

### gen_lattice.pl

Call Conexp functionality using its binary jar as a library to perform
an FCA analysis on the specified context. There's a twin script called
`gen_lattice.wls` that does exactly the same thing with the same
invocation interface, but using Wolframscript. This is a Perl port of
that script, and it's the preferred method to interface with Conexp as
it is faster and easier to set up, as it elliminates the requirement
to install the Wolfram Enigne and put a license in place.

Invocation:

`gen_lattice.pl «DSN» «context» «lang code» «debug flag»`

* `«DSN»`: Data Source Name, currently the name of the Sqlite3
  database file.
* `«context»`: name in the database of the context to process.
* `«lang code»`: language code of the context, afecting the render of
  the name of Attributes and Objects.
* `«debug flag»`: optional. `1` or `0` (default), makes the generator
  print to standard error the result of the operations interfacing
  with Conexp as the FCA processes are performed.

Output is sent to standard output.

### gen_pages.sh

Regenerates Gravity Tree using
[`gen_gravitytree.sh`](#gen_gravitytreesh) and all pages from Master
Markdown files for all languages configured in the database. Calls
[`gen_pages.pl`](#gen_pagespl) for each master, using `--force`.

Invocation:

`gen_pages.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).
* [`MASTER_NAME`](configuration.md#configuration-and-overriding) environtment variable
  determines the name pattern of the Master Markdown files to use as input.

### gen_gravitytree.sh

This is a bespoke script written to convert the resources in the
project's `gravity-tree` directory (`projects/Theories/gravity-tree`)
into the web-friendly version that goes to `$SITEDIR/gravity-tree`.
Projects without that directory skip it. The Inkscape export
`gravity-tree.svg` is kept in the project directory and only
regenerated when `GravityTree2024Fotos.svg` is newer, so Inkscape is
only needed then; Imagemagick 6.q16 is always needed (see
[Installation Observations](installation.md#observations)).

Invocation:

`gen_gravitytree.sh`

* This program takes no arguments. Configuration is done through
  [`PROJECTDIR` and `SITEDIR`](configuration.md#configuration-and-overriding)
  environment variables.

### gen_pages.pl

This is the core of the Template Processor. It takes a [Master
Markdown](master-markdowns.md#master-markdowns) file as input and generates all of the
HTML files specified in the [Pages section](master-markdowns.md#pages). Only the HTML
files that are older than the input file are processed, unless the
force flag is used.

Invocation:

`gen_pages.pl «master file» [«target» | «force flag» | «clean flag»]`

* `«master file»`: name of the Master Markdown file to parse and
  process.
* `«target»`: Specifies a specific output file that is to be
  generated, instead of all of them (compared against the [`output`
  Page Configuration](master-markdowns.md#page-configuration) value of each Page).
* `«force flag»`: If `--force` is specified, all of the pages are
  regenerated.
* `«clean flag»`: If `--clean` is specified the files that would be
  generated are deleted instead of processing the pages.
