# Diagram Editor

Among the [Diagram Pages input files](master-markdowns.md#diagram-pages) there are two
related to the visual presentation of the data: `pos.json` and
`config.js`. The Diagram Editor allows to graphically work on the
parameters and values of these files and get the new data.

To access the Diagram Editor, just use the web browser and visit the
corresponding diagram's page.

> ℹ️*Note: Due to modern web browser policies, you won't be able to open
> the page through the file system (URL beginning with `file://`
> scheme), so you will have to launch a local web server for local
> browsing. You can do that by running
> `scripts/commands/http-server.command`*

If you open the diagram page through the loopback device (where the
URL has the address 127.0.0.1, such as
<http://127.0.0.1:8080/theories/en/basic/>), you will automatically
have the `➀ Editor` button. Otherwise, you can force the activation of
the editor with two other methods:

* Add the `editor` query parameter: visit the diagram page using the
  original URL with `?editor` appended at the end. So, instead of
  visiting
  <https://remo.cua.uam.mx/vis/Exploratorium/theories/en/basic>, visit
  <https://remo.cua.uam.mx/vis/Exploratorium/theories/en/basic?editor>
* Use the diagram's configuration file: in the corresponding
  `config.js` file, set the value for `USE_EDITOR` to `true`.

Here is a screenshot of a diagram page with the Diagram Editor activated:

---
![Lattice Editor Toolbar][lattice_editor_toolbar]
---

You can now proceed to move the diagram's nodes as needed. Once you
are done with the changes, click on the `➁ JSON Get` button. This will
populate the adjacent text box with the JSON code representing the
position of the nodes in the diagram. As per most standard web pages
and browsers, you can stretch the text box by dragging it by the
corner if you wish to inspect the code.

Now the JSON code has to be put in the corresponding diagram's
`pos.json` file in the project directory
(`projects/«name»/diagrams/«lang»/«context»/pos.json`) to make the
changes permanent. To facilitate this, you
can click on the `➂ JSON Copy` button to copy the entirety of the code
onto the clipboard, allowing you to open the `pos.json` file with a text
editor and replace the old code with a paste operation.

> ⚠️*Warning: do not reload or navigate away from the web page while
> you have changes pending to be saved or you will lose your work. The
> changes made to the diagrams do not persist between visits.*

The second row of the editor interface allows you to modify the
viewboxe's geometry. To save those changes, click on the `➃ Viewbox
Copy` button so that the geometry values are put onto the
clipboard. Open the corresonding `config.js` file in the project directory and replace the
`VIEWBOX` value with the new one. Respect the quotation marks while
doing so.

[lattice_editor_toolbar]: images/lattice_editor.png
