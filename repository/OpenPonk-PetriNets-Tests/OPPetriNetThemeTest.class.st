"
Tests light and dark diagram theme rendering, live theme switching, selection preservation, per-diagram export theme overrides, and simulation highlight adaptation for Petri Net diagrams.
"
Class {
	#name : 'OPPetriNetThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'existingWindows'
	],
	#category : 'OpenPonk-PetriNets-Tests-DiagramElements',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'running' }
OPPetriNetThemeTest >> setUp [

	super setUp.
	existingWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet
]

{ #category : 'running' }
OPPetriNetThemeTest >> tearDown [

	| currentWindows |
	existingWindows ifNotNil: [
			currentWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
			(currentWindows difference: existingWindows) do: #delete.
			existingWindows := nil ].
	super tearDown
]

{ #category : 'tests' }
OPPetriNetThemeTest >> testShapesTokensArcsAndSelectionRenderAndSwitchThemeLive [

	| lightTheme darkTheme canvas diagram emptyPlace singleTokenPlace multiTokenPlace transition normalArc inhibitorArc resetArc emptyPlaceShape singlePlaceShape multiPlaceShape transitionShape normalArcShape inhibitorArcShape resetArcShape multiPlaceSelectable transitionSelectable normalArcSelectable inhibitorArcSelectable unrenderedPlace unrenderedTransition unrenderedArc customFill |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram := OPOpenPonkDiagram new.
	diagram canvas: canvas.

	emptyPlace := OPPetriNetPTPlace named: 'Empty'.
	singleTokenPlace := (OPPetriNetPTPlace named: 'One')
		                    tokens: 1;
		                    yourself.
	multiTokenPlace := (OPPetriNetPTPlace named: 'Many')
		                   tokens: 5;
		                   yourself.
	transition := OPPetriNetTransition named: 'Fire'.
	normalArc := (OPPetriNetNormalArc from: multiTokenPlace to: transition)
		             name: 'in';
		             weight: 2;
		             yourself.
	inhibitorArc := (OPPetriNetInhibitorArc from: emptyPlace to: transition)
		                name: 'inh';
		                yourself.
	resetArc := (OPPetriNetResetArc from: singleTokenPlace to: transition)
		            name: 'rst';
		            yourself.

	emptyPlaceShape := (OPPetriNetPTPlaceShape in: diagram)
		                   modelElement: emptyPlace;
		                   yourself.
	singlePlaceShape := (OPPetriNetPTPlaceShape in: diagram)
		                    modelElement: singleTokenPlace;
		                    yourself.
	multiPlaceShape := (OPPetriNetPTPlaceShape in: diagram)
		                   modelElement: multiTokenPlace;
		                   yourself.
	customFill := Color fromHexString: 'BCE2FE'.
	multiPlaceShape fillColor: customFill.
	transitionShape := (OPPetriNetTransitionShape in: diagram)
		                   modelElement: transition;
		                   yourself.
	normalArcShape := (OPPetriNetNormalArcShape in: diagram)
		                  modelElement: normalArc;
		                  source: multiPlaceShape;
		                  target: transitionShape;
		                  yourself.
	inhibitorArcShape := (OPPetriNetInhibitorArcShape in: diagram)
		                     modelElement: inhibitorArc;
		                     source: emptyPlaceShape;
		                     target: transitionShape;
		                     yourself.
	resetArcShape := (OPPetriNetResetArcShape in: diagram)
		                 modelElement: resetArc;
		                 source: singlePlaceShape;
		                 target: transitionShape;
		                 yourself.

	unrenderedPlace := OPPetriNetPTPlaceShape forModelElement: emptyPlace.
	unrenderedPlace updateRenderFromTheme.
	unrenderedTransition := OPPetriNetTransitionShape forModelElement: transition.
	unrenderedTransition updateRenderFromTheme.
	unrenderedArc := OPPetriNetNormalArcShape forModelElement: normalArc.
	unrenderedArc updateRenderFromTheme.
	multiPlaceSelectable := nil.
	transitionSelectable := nil.
	normalArcSelectable := nil.
	inhibitorArcSelectable := nil.

	OPDiagramTheme use: lightTheme during: [
			emptyPlaceShape renderIn: canvas.
			singlePlaceShape renderIn: canvas.
			multiPlaceShape renderIn: canvas.
			transitionShape renderIn: canvas.
			normalArcShape renderIn: canvas.
			inhibitorArcShape renderIn: canvas.
			resetArcShape renderIn: canvas.

			self assert: emptyPlaceShape roassalShape color equals: lightTheme surfaceColor.
			self assert: emptyPlaceShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: (emptyPlaceShape roassalShape propertyAt: #RSLabeled) color equals: lightTheme textColor.
			self assert: emptyPlaceShape tokenCircle color equals: Color transparent.
			self assert: emptyPlaceShape tokenLabel color equals: lightTheme textColor.

			self assert: singlePlaceShape tokenCircle color equals: lightTheme inkColor.
			self assert: singlePlaceShape tokenLabel text equals: ''.

			self assert: multiPlaceShape fillColor equals: customFill.
			self assert: multiPlaceShape roassalShape color equals: customFill.
			self assert: multiPlaceShape tokenCircle color equals: lightTheme inkColor.
			self assert: multiPlaceShape tokenLabel color equals: lightTheme textColor.
			self assert: multiPlaceShape tokenLabel text equals: '5'.

			self assert: transitionShape roassalShape color equals: lightTheme surfaceColor.
			self assert: transitionShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: (transitionShape roassalShape propertyAt: #RSLabeled) color equals: lightTheme textColor.
			self assert: (transitionShape instVarNamed: #icon) color equals: lightTheme successColor.

			self assert: normalArcShape roassalShape color equals: lightTheme inkColor.
			self assert: normalArcShape roassalShape markerEnd shape paint equals: lightTheme inkColor.
			self assert: normalArcShape ownedElements first roassalShape color equals: lightTheme textColor.
			self assert: normalArcShape ownedElements second roassalShape color equals: lightTheme textColor.

			self assert: inhibitorArcShape roassalShape color equals: lightTheme inkColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape color equals: lightTheme surfaceColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape borderColor equals: lightTheme inkColor.

			self assert: resetArcShape roassalShape color equals: lightTheme inkColor.
			self assert: resetArcShape roassalShape markerEnd shape color equals: lightTheme surfaceColor.
			self assert: resetArcShape roassalShape markerEnd shape borderColor equals: lightTheme inkColor.

			multiPlaceSelectable := multiPlaceShape roassalShape propertyAt: OPRSSelectable.
			transitionSelectable := transitionShape roassalShape propertyAt: OPRSSelectable.
			normalArcSelectable := normalArcShape roassalShape propertyAt: OPRSSelectable.
			inhibitorArcSelectable := inhibitorArcShape roassalShape propertyAt: OPRSSelectable.
			multiPlaceSelectable announceHighlight: multiPlaceShape roassalShape source: canvas.
			transitionSelectable announceHighlight: transitionShape roassalShape source: canvas.
			normalArcSelectable announceHighlight: normalArcShape roassalShape source: canvas.
			inhibitorArcSelectable announceHighlight: inhibitorArcShape roassalShape source: canvas ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.

			self assert: emptyPlaceShape roassalShape color equals: darkTheme surfaceColor.
			self assert: emptyPlaceShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: (emptyPlaceShape roassalShape propertyAt: #RSLabeled) color equals: darkTheme textColor.
			self assert: emptyPlaceShape tokenCircle color equals: Color transparent.
			self assert: emptyPlaceShape tokenLabel color equals: darkTheme textColor.

			self assert: singlePlaceShape tokenCircle color equals: darkTheme inkColor.

			self assert: multiPlaceShape fillColor equals: customFill.
			self assert: multiPlaceShape roassalShape color equals: (darkTheme adaptFillColor: customFill).
			self assert: multiPlaceShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: multiPlaceShape tokenCircle color equals: darkTheme inkColor.
			self assert: multiPlaceShape tokenLabel color equals: darkTheme textColor.

			self assert: transitionShape roassalShape color equals: darkTheme surfaceColor.
			self assert: transitionShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: (transitionShape roassalShape propertyAt: #RSLabeled) color equals: darkTheme textColor.
			self assert: (transitionShape instVarNamed: #icon) color equals: darkTheme successColor.

			self assert: normalArcShape roassalShape color equals: darkTheme selectionColor.
			self assert: normalArcShape roassalShape markerEnd shape paint equals: darkTheme selectionColor.
			self assert: normalArcShape ownedElements first roassalShape color equals: darkTheme textColor.
			self assert: normalArcShape ownedElements second roassalShape color equals: darkTheme textColor.

			self assert: inhibitorArcShape roassalShape color equals: darkTheme selectionColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape color equals: darkTheme surfaceColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape borderColor equals: darkTheme selectionColor.

			self assert: resetArcShape roassalShape color equals: darkTheme inkColor.
			self assert: resetArcShape roassalShape markerEnd shape color equals: darkTheme surfaceColor.
			self assert: resetArcShape roassalShape markerEnd shape borderColor equals: darkTheme inkColor.

			multiPlaceSelectable announceUnHightlight: multiPlaceShape roassalShape source: canvas.
			transitionSelectable announceUnHightlight: transitionShape roassalShape source: canvas.
			normalArcSelectable announceUnHightlight: normalArcShape roassalShape source: canvas.
			inhibitorArcSelectable announceUnHightlight: inhibitorArcShape roassalShape source: canvas.

			self assert: multiPlaceShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: transitionShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: normalArcShape roassalShape color equals: darkTheme inkColor.
			self assert: normalArcShape roassalShape markerEnd shape paint equals: darkTheme inkColor.
			self assert: inhibitorArcShape roassalShape color equals: darkTheme inkColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape borderColor equals: darkTheme inkColor.

			"Per-diagram light override (export from dark canvas) must update empty markers and shapes without mutating global theme"
			diagram useDiagramTheme: lightTheme during: [
					diagram updateRenderFromTheme.
					self assert: emptyPlaceShape roassalShape color equals: lightTheme surfaceColor.
					self assert: emptyPlaceShape roassalShape borderColor equals: lightTheme inkColor.
					self assert: (transitionShape instVarNamed: #icon) color equals: lightTheme successColor.
					self assert: inhibitorArcShape roassalShape color equals: lightTheme inkColor.
					self assert: inhibitorArcShape roassalShape markerEnd shape color equals: lightTheme surfaceColor.
					self assert: inhibitorArcShape roassalShape markerEnd shape borderColor equals: lightTheme inkColor.
					self assert: resetArcShape roassalShape markerEnd shape color equals: lightTheme surfaceColor ].
			diagram updateRenderFromTheme.
			self assert: emptyPlaceShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: inhibitorArcShape roassalShape markerEnd shape color equals: darkTheme surfaceColor ]
]

{ #category : 'tests' }
OPPetriNetThemeTest >> testSimulatedTokensUseSimulationAccentColorAndSwitchThemeLive [

	| lightTheme darkTheme petriNet sourcePlace targetPlace transition project diagram projectController plugin editor diagramController simulationGui sourceShape targetShape |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	petriNet := OPPetriNet named: 'Simulated Token Theme Net'.
	sourcePlace := (OPPetriNetPTPlace named: 'P1')
		               tokens: 3;
		               yourself.
	targetPlace := OPPetriNetPTPlace named: 'P2'.
	transition := OPPetriNetTransition named: 'T1'.
	petriNet
		add: sourcePlace;
		add: targetPlace;
		add: transition;
		add: (OPPetriNetNormalArc from: sourcePlace to: transition);
		add: (OPPetriNetNormalArc from: transition to: targetPlace).

	project := OPProject named: 'Petri Net Simulated Token Theme Test'.
	project addModel: petriNet.
	diagram := OPOpenPonkDiagram forModelElement: petriNet.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	plugin := OPPluginRegistry default plugins detect: [ :eachPlugin | eachPlugin isKindOf: OPPetriNetsPlugin ].
	editor := OPEditor on: plugin.
	diagramController := OPPetriNetController new.
	projectController addDiagramController: diagramController.
	diagramController
		editor: editor;
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: petriNet.

	OPDiagramTheme use: lightTheme during: [
			petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
			sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
			targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
			simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
			[
				self assert: sourceShape tokenCircle color equals: lightTheme inkColor.
				self assert: sourceShape tokenLabel color equals: lightTheme textColor.
				self assert: sourceShape tokenLabel text equals: '3'.
				self assert: targetShape tokenCircle color equals: Color transparent.

				simulationGui session step.
				self assert: sourceShape tokenCircle color equals: lightTheme simulationAccentColor.
				self assert: sourceShape tokenLabel color equals: lightTheme simulationAccentColor.
				self assert: sourceShape tokenLabel text equals: '2'.
				self assert: targetShape tokenCircle color equals: lightTheme simulationAccentColor.
				self assert: targetShape tokenLabel text equals: ''.

				simulationGui session step.
				self assert: targetShape tokenCircle color equals: lightTheme simulationAccentColor.
				self assert: targetShape tokenLabel color equals: lightTheme simulationAccentColor.
				self assert: targetShape tokenLabel text equals: '2'.

				OPDiagramTheme use: darkTheme during: [
						diagram updateRenderFromTheme.
						diagramController refreshHighlightersAfterThemeChange.
						OPDiagramTheme announceThemeChanged.

						self assert: sourceShape tokenCircle color equals: darkTheme simulationAccentColor.
						self assert: sourceShape tokenLabel color equals: darkTheme simulationAccentColor.
						self assert: targetShape tokenCircle color equals: darkTheme simulationAccentColor.
						self assert: targetShape tokenLabel color equals: darkTheme simulationAccentColor.
						self assert: targetShape tokenLabel text equals: '2'.

						simulationGui close.
						self assert: sourceShape tokenCircle color equals: darkTheme inkColor.
						self assert: sourceShape tokenLabel color equals: darkTheme textColor.
						self assert: sourceShape tokenLabel text equals: '3'.
						self assert: targetShape tokenCircle color equals: Color transparent.
						self assert: targetShape tokenLabel color equals: darkTheme textColor.
						self assert: targetShape tokenLabel text equals: '' ] ] ensure: [
				(simulationGui isNotNil and: [ simulationGui isOpen ]) ifTrue: [ simulationGui close ] ] ]
]

{ #category : 'tests' }
OPPetriNetThemeTest >> testSimulationGUIHighlightsUseDiagramThemeAndRefreshLive [

	| lightTheme darkTheme petriNet sourcePlace targetPlace transition project diagram projectController plugin editor diagramController simulationGui transitionShape unboundController stepAllButton initialIcon |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	petriNet := OPPetriNet named: 'Theme Sim Net'.
	sourcePlace := (OPPetriNetPTPlace named: 'P1')
		               tokens: 2;
		               yourself.
	targetPlace := OPPetriNetPTPlace named: 'P2'.
	transition := OPPetriNetTransition named: 'T1'.
	petriNet
		add: sourcePlace;
		add: targetPlace;
		add: transition;
		add: (OPPetriNetNormalArc from: sourcePlace to: transition);
		add: (OPPetriNetNormalArc from: transition to: targetPlace).

	project := OPProject named: 'Petri Net Theme Sim Test'.
	project addModel: petriNet.
	diagram := OPOpenPonkDiagram forModelElement: petriNet.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	plugin := OPPluginRegistry default plugins detect: [ :eachPlugin | eachPlugin isKindOf: OPPetriNetsPlugin ].
	editor := OPEditor on: plugin.
	diagramController := OPPetriNetController new.
	projectController addDiagramController: diagramController.
	diagramController
		editor: editor;
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: petriNet.

	OPDiagramTheme use: lightTheme during: [
			petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
			transitionShape := (diagramController controllerForModel: transition) roassalShape.
			simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
			[
				self assert: simulationGui diagramTheme equals: lightTheme.
				self assert: transitionShape borderColor equals: lightTheme successColor.
				self assert: transitionShape border width equals: 2.

				stepAllButton := simulationGui buttons detect: [ :eachButton | eachButton label = 'Step (all)' ].
				initialIcon := stepAllButton icon.
				simulationGui controlsPresenter refreshIcons.
				self assert: stepAllButton icon equals: initialIcon.

				OPDiagramTheme use: darkTheme during: [
						diagram updateRenderFromTheme.
						diagramController refreshHighlightersAfterThemeChange.
						OPDiagramTheme announceThemeChanged.

						self assert: simulationGui diagramTheme equals: darkTheme.
						self assert: transitionShape borderColor equals: darkTheme successColor.
						self assert: transitionShape border width equals: 2.

						simulationGui close.
						self assert: transitionShape borderColor equals: darkTheme inkColor ] ] ensure: [
				(simulationGui isNotNil and: [ simulationGui isOpen ]) ifTrue: [ simulationGui close ] ] ].

	unboundController := OPPetriNetController new.
	OPDiagramTheme use: darkTheme during: [
			| gui |
			gui := OPPetriNetSimulationGUI new.
			gui instVarNamed: #diagramController put: unboundController.
			self assert: gui diagramTheme equals: darkTheme ]
]
