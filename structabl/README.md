# Structabl

Workflow skills for Structabl ERP in Claude: importing a BOM as an assembly, reordering stock per supplier, receiving a purchase order, picking a production order or project, tracing a serial number, reserving project stock and handling stock in a partial unit of measure.

## Use it

Ask Claude in Cowork or Claude Code, for example "reorder what is low on stock" or "pick LOT-0012". The skills guide Claude step by step through the workflow and have it confirm every change with you first; inventory changes are shown as a plan you approve.

The skills work with the Structabl connector of the Structabl Mac app. This plugin does not include or install that connector.

## Install

- **Claude (Cowork):** Customize ▸ Plugins, find Structabl in the directory and select Add.
- **Claude Code:** `/plugin install structabl --marketplace structabl/claude-plugin`

## Requirements

- A Mac with [Structabl](https://structabl.com) installed and signed in, with an active subscription or trial.
- The Structabl connector.

## What the plugin contains

- **Skills** (`skills/`): plain-text workflow instructions. They run no code.
- The plugin contains no programs, scripts or MCP servers and starts nothing.

## Data

The skills send nothing anywhere and store nothing. See the [privacy policy](https://structabl.com/privacy-policy/).

## License

Proprietary, see `LICENSE`. Use requires the Structabl app and a valid subscription or trial.
