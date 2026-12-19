# Structabl

Workflow skills for Structabl ERP in Claude: importing a BOM as an assembly, reordering stock per supplier, receiving a purchase order, picking a production order or project, tracing a serial number, reserving project stock and handling stock in a partial unit of measure.

## Use it

Ask Claude in Cowork or Claude Code. The skills guide Claude step by step through the workflow and have it confirm every change with you first; inventory changes are shown as a plan you approve. Examples:

- "Reorder what is low on stock."
- "Turn this BOM into an assembly." (with a BOM file attached)
- "Receive purchase order PO-0042."
- "Pick LOT-0012."
- "Where is serial number SN-1001 now?"
- "Reserve the stock for project PRJ-0007."

The skills work with the Structabl connector of the Structabl Mac app. This plugin does not include that connector.

## Add the plugin

In Claude (Cowork): Customize ▸ Plugins, find Structabl in the directory and select Add.

## Troubleshooting

- Claude says the Structabl tools are not available: make sure the Structabl Mac app is running and signed in on the same Mac.
- Claude cannot find an item or order: check the number or name in Structabl; Claude sees the same data as your user in the app.

## Support

Questions, problems or security concerns: contact Structabl through [structabl.com](https://structabl.com), or open an issue in this repository on GitHub.

## Requirements

- The [Structabl](https://structabl.com) Mac app, signed in, with an active subscription or trial.
- The Structabl connector.

## What the plugin contains

- **Skills** (`skills/`): plain-text workflow instructions. They run no code.
- The plugin contains no programs, scripts or MCP servers and starts nothing.

## Data

The skills send nothing anywhere and store nothing. See the [privacy policy](https://structabl.com/privacy-policy/).

## License

Proprietary, see `LICENSE`. Use requires the Structabl app and a valid subscription or trial.
