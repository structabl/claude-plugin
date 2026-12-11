# Structabl

Work with your Structabl ERP data from Claude: search and update parts and assemblies, check and move inventory, prepare and receive purchase orders, run projects and production orders, and print labels and documents.

## Use it

Add the plugin, keep the Structabl Mac app signed in, and ask Claude in Cowork or Claude Code, for example "what is low on stock?" or "pick LOT-0012". The plugin's skills guide Claude through the main workflows: importing a BOM as an assembly, reordering stock per supplier, receiving a purchase order, picking a production order or project, tracing a serial number and reserving project stock. Claude confirms every change with you first; inventory changes are shown as a plan you approve.

## Install

- **Claude (Cowork):** Customize ▸ Plugins, find Structabl in the directory and select Add.
- **Claude Code:** `/plugin install structabl --marketplace structabl/claude-plugin`

## Requirements

- A Mac with [Structabl](https://structabl.com) installed in the Applications folder (from the App Store) and signed in, with an active subscription or trial.
- Cowork on that Mac, or Claude Code. Claude chat does not run a plugin's local connector.

## What the plugin runs

- **Skills** (`skills/`): plain-text workflow instructions. They run no code.
- **Local connector**: the `structabl-mcp` bridge, a small helper program that ships inside the Structabl app (`/Applications/Structabl.app/Contents/Helpers/structabl-mcp`), sandboxed and signed with the app. The plugin itself contains no programs. Claude starts the helper on your Mac when the plugin loads; it updates with the app. Its full source is published next to this plugin in the repository (`bridge/main.swift`).
  - It answers the MCP handshake itself and forwards every other request, unchanged, to the Structabl app over a Unix socket in the app's shared container (`~/Library/Group Containers/JPP9728NL8.structabl.mcp/mcp.sock`).
  - When the app is not running, it starts it in the background.
  - It writes diagnostics to standard error only.

## Data

The bridge makes no network connections and stores nothing. Claude reads and changes your organization's Structabl data through the Structabl app, with your own user's permissions; the app syncs that data with Structabl's cloud database as it always does. The plugin sends nothing to any other service. See the [privacy policy](https://structabl.com/privacy-policy/).

## License

Proprietary, see `LICENSE`. Use requires the Structabl app and a valid subscription or trial.
