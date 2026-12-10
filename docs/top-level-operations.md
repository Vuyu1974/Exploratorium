# Top-level Operations

These are the most important programs to run while working on the
project. All of the other programs that these two invoke are specific
steps of the whole processing, but it is not really much more
productive to call them directly, so as an end-user, most of the
attention should be put on these programs, and the documentation of
the other, lower-level programs should be regarded as information for
development purposes or to isolate execution failures.

## init.sh

This will take a project that has just been cloned from git,
[initialize the database](database-operations.md#db_initsh) and then [generate the whole web
site](#buildsh). It can be useful if changes to the database or other
sources have just been pulled from git and we want to regenerate the
whole thing.

This program will force the regeneration of all of the lattice files,
regardless of changes in the database. Otherwise, it's the equivalent
of just calling [db_init.sh](database-operations.md#db_initsh) and then
[build.sh](#buildsh), which is what is done when working in the
[database workflow](database-operations.md#database-workflow).

> ℹ️*Note: since this program invokes [db_init.sh](database-operations.md#db_initsh), it
> should not be called if there are changes to the database that have
> not been dumped back to SQL statements or these changes will be
> reverted to what the SQL scripts indicate (although a backup is
> produced to mitigate the damage in case this happens by
> accident). If there are pending changes on the database ahd you want
> to see how these changes look on the web page, use
> [build.sh](#buildsh)*

Invocation:

`init.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

## build.sh

Assume the database is up and running and regenerate the whole web
site: [catalogs](web-content.md#gen_diagram_catalogssh),
[lattices](web-content.md#gen_latticessh) and [web pages](web-content.md#gen_pagessh).

Invocation:

`build.sh [«DSN»]`

* `«DSN»`: optional Data Source Name, see [`DEFAULT_DBDSN`](configuration.md#configuration-and-overriding).

Also, you can double-click or run
[scripts/commands/rebuild.command](../scripts/commands/rebuild.command)
from your file browser if that is an available option.


## deploy.sh

This program is used to upload all of `SITEDIR` to the production web
host (remo, or the value of
[`DEPLOY_HOST`](configuration.md#configuration-and-overriding)). Your
`$HOME/.ssh/config` has to be correctly configured to perform the
transmission, which is done using rsync over an ssh connection for
performance: only those files that are detected as changed are
uploaded to the server.

Here is an example of an
[ssh_config](https://linux.die.net/man/5/ssh_config) section that
would make this work, assuming that the relevant asymetric keys have
been set up correctly for the default
[`DEPLOY_HOST`](configuration.md#configuration-and-overriding):

```
Host remo
	Hostname remo.cua.uam.mx
	User remousr
	IdentityFile ~/.ssh/remo.rsa
```

Check any of many Internet tutorials on how to set up passwordless ssh
authentication through asymmetric keys to get everything set
up. Here's one from the University of Indiana on how to do it in [9
easy steps](https://kb.iu.edu/d/aews).

In some cases you may have to discuss ssh access and allowed
authentication methods with your production host administrator. If a
non-interactive access method is not arranged, you may have to provide
a password every time you deploy.

Invocation:

`deploy.sh`

* This program takes no arguments. Configuration is done through
  [`DEPLOY_HOST` and
  `DEPLOY_REMOTEDIR`](configuration.md#configuration-and-overriding) environment
  variables.
