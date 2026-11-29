# Getting started

[← README](../../README.md) · [Français](../fr/getting-started.md)

## Requirements

4D v21, project mode. See [Compatibility](compatibility.md).

## Install as a component

**Option 1: dependencies.json (recommended)**

1. Clone or copy the repository into a folder named `AJUI_flex`, next to your host project folder:
   ```
   MyApp/
     Project/
   AJUI_flex/
     Project/
     Resources/
   ```
2. Declare it in the host's `Project/Sources/dependencies.json`:
   ```json
   { "dependencies": { "AJUI_flex": {} } }
   ```
3. Restart the host project.

**Option 2: Components folder**

Copy the repository folder into the host's `Components` folder and rename it `AJUI_flex.4dbase`,
then restart the host.

The component publishes its classes in the `flex` namespace: `cs.flex.FlexLayout` and
`cs.flex.FlexEngine`. Shared methods (`FlexLayout_demo`, `FlexLayout_demoNested`,
`FlexEngine_runFixture`, `FlexEngine_bench`) can be called from the host.

## Check the installation

Run `FlexEngine_runFixture` from the host. It replays the reference fixture and shows
`2342/2342` when the engine matches Chrome. The JSON report is copied to the pasteboard.

## First layout

1. In a form, draw a container object (a rectangle named `box`, for example). If the window is
   resizable, set its horizontal and vertical sizing to *Grow*.
2. Add the objects to lay out and give them a common prefix: `item_1`, `item_2`, …
3. Enable the `On Load` and `On Resize` events, and write the form method:

```4d
Case of 
	: (FORM Event.code=On Load)
		Form.flex:=cs.flex.FlexLayout.new("box"; "item_"; {wrap: "wrap"; gap: 8; padding: 10})
		Form.flex.apply()
	: (FORM Event.code=On Resize)
		Form.flex.apply()
End case 
```

Pass `""` as the container to use the whole window (or the subform object).

To change the layout at runtime, edit the style or an item, then call `apply()` again:

```4d
Form.flex.style.justifyContent:="center"
Form.flex.item("item_2").grow:=1
Form.flex.apply()
```

Next: [API reference](api-reference.md), [Examples](examples.md).
