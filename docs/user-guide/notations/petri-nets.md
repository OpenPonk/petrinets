# Petri Net

The **Petri Net** notation models concurrent systems with places, tokens, transitions, and weighted, inhibitor, or reset arcs, and lets you simulate token firing step by step or continuously.

![Petri Net example diagram with places, tokens, transitions, and arcs](../images/notation-petri-nets.png)

## Palette and Key Elements

| Palette Tool | Use | Key Properties |
| --- | --- | --- |
| **Place** | Holds tokens representing system state or resources. | **Name**, **Tokens** (initial token count), **Capacity** (maximum allowed tokens). |
| **Transition** | Event that fires when input conditions are met. | **Name**. |
| **Arc** | Standard directed arc between a **Place** and a **Transition**. | **Weight** (number of tokens consumed or produced on firing). |
| **Inhibitor Arc** | Connects a **Place** to a **Transition** (circle arrowhead); blocks firing while the place contains any tokens. | Connects place to transition. |
| **Reset Arc** | Connects a **Place** to a **Transition** (double arrowhead); removes all tokens from the place when the transition fires. | Connects place to transition. |

## Simulating a Petri Net

Click **Model → Simulation** to open the Petri Net simulation toolbar:

- **Play (random)** / **Pause:** Continuously fires randomly chosen enabled transitions.
- **Step (random):** Fires one randomly chosen enabled transition.
- **Step (all):** Fires all currently enabled transitions in one step.
- **Reset:** Stops the simulation and restores the initial token counts.
- **Save state:** Writes the current token distribution back into the model.
- **Step delay** and **Animate steps:** Control playback speed and visual token animation on the canvas.

You can also click directly on an enabled transition on the canvas during simulation to fire it manually.

For general editing, waypoints, layouts, and exports, see [Working with Diagrams](../working-with-diagrams.md) and [Saving and Exporting](../saving-and-exporting.md).

## Built-In Example

Open the example directly inside OpenPonk, or select **Petri Net** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Petri Net Example](openponk://template/OPPetriNetsPlugin/Petri%20Net%20Example) — Demonstrates places with tokens, transitions, normal arcs, an inhibitor arc, and a reset arc.
