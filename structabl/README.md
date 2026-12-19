# Structabl

Work with your Structabl ERP data from Claude: search and update parts and assemblies, check and move inventory, prepare and receive purchase orders, run projects and production orders, and print labels and documents.

## Use it

Add the plugin, add the Structabl connector (below), keep the Structabl Mac app signed in, and ask Claude in Cowork or Claude Code, for example "what is low on stock?" or "pick LOT-0012". The plugin's skills guide Claude through the main workflows: importing a BOM as an assembly, reordering stock per supplier, receiving a purchase order, picking a production order or project, tracing a serial number and reserving project stock. Claude confirms every change with you first; inventory changes are shown as a plan you approve.

## Install

- **Claude (Cowork):** Customize ▸ Plugins, find Structabl in the directory and select Add.
- **Claude Code:** `/plugin install structabl --marketplace structabl/claude-plugin`

## Add the Structabl connector

The skills work through the Structabl connector, a local helper that ships inside the Structabl Mac app. This plugin does not start it; add it once:

- **Cowork:** in Structabl, open Profile ▸ AI Connectors ▸ Install Claude Plugin… and upload the saved plugin in Customize ▸ Plugins. It contains the connector and these same skills, so it replaces this listing.
- **Claude Code:** `claude mcp add structabl -- /Applications/Structabl.app/Contents/Helpers/structabl-mcp`

## Requirements

- A Mac with [Structabl](https://structabl.com) installed in the Applications folder (from the App Store) and signed in, with an active subscription or trial.
- Cowork on that Mac, or Claude Code. Claude chat does not run a local connector.

## What the plugin runs

- **Skills** (`skills/`): plain-text workflow instructions. They run no code. The plugin contains no programs and starts nothing.
- The connector you add separately is the `structabl-mcp` bridge inside the Structabl app, sandboxed and signed with the app. Its full source is published next to this plugin in the repository (`bridge/main.swift`). It forwards requests to the Structabl app over a Unix socket in the app's shared container, starts the app when it is not running, and writes diagnostics to standard error only.

## Data

The skills send nothing anywhere. The connector makes no network connections and stores nothing; Claude reads and changes your organization's Structabl data through the Structabl app, with your own user's permissions, and the app syncs that data with Structabl's cloud database as it always does. See the [privacy policy](https://structabl.com/privacy-policy/).

## License

Proprietary, see `LICENSE`. Use requires the Structabl app and a valid subscription or trial.
