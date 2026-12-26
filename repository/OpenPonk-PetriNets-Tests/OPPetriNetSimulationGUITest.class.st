"
Headless UI tests for the Petri Net simulation GUI presenter, simulation model command, and transition play-click integration. Verifies modular playback controls, save/reset and step-all behavior, highlighter flash delegation for transition actions, and window lifecycle cleanup.
"
Class {
	#name : 'OPPetriNetSimulationGUITest',
	#superclass : 'OPAbstractUITest',
	#instVars : [
		'openWindowsBefore',
		'petriNet',
		'sourcePlace',
		'targetPlace',
		'transition',
		'editor',
		'diagramController',
		'simulationGui'
	],
	#category : 'OpenPonk-PetriNets-Tests-Simulation',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'Simulation'
}

{ #category : 'running' }
OPPetriNetSimulationGUITest >> buildPetriNetModel [

	petriNet := OPPetriNet named: 'Simulation Net'.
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
		add: (OPPetriNetNormalArc from: transition to: targetPlace)
]

{ #category : 'running' }
OPPetriNetSimulationGUITest >> setUp [

	| project diagram projectController plugin |
	super setUp.
	openWindowsBefore := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	self buildPetriNetModel.
	project := OPProject named: 'Petri Net Simulation Test'.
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
		model: petriNet
]

{ #category : 'running' }
OPPetriNetSimulationGUITest >> tearDown [

	(simulationGui isNotNil and: [ simulationGui isOpen ]) ifTrue: [ simulationGui close ].
	self currentWorld submorphs
		select: [ :eachMorph | eachMorph isSystemWindow and: [ (openWindowsBefore includes: eachMorph) not ] ]
		thenDo: [ :eachWindow | eachWindow delete ].
	simulationGui := nil.
	diagramController := nil.
	editor := nil.
	petriNet := nil.
	sourcePlace := nil.
	targetPlace := nil.
	transition := nil.
	openWindowsBefore := nil.
	super tearDown
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testAddingEditingAndRemovingNoteDoesNotMarkSteppedSimulationStale [

	| undoManager createNoteCommand note noteViewModel |
	diagramController showAllElements.
	simulationGui := OPPetriNetSimulationGUI new.
	simulationGui diagramController: diagramController.
	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	[
		simulationGui session step.
		self assert: simulationGui session hasStepped description: 'Simulation must be stepped before adding diagram note'.
		undoManager := diagramController undoManager.

		createNoteCommand := OPCreateNodeCommand
			                     controllerClass: OPNoteController
			                     parentModel: petriNet
			                     diagramController: diagramController
			                     position: 40 @ 40.
		undoManager inTransactionLabeled: 'Add note' do: [ undoManager execute: createNoteCommand ].
		self deny: simulationGui session isStale description: 'Adding a diagram-only OPNote must not mark simulation stale'.

		note := createNoteCommand model.
		noteViewModel := diagramController projectController viewModelRegistry viewModelFor: note.
		undoManager inTransactionLabeled: 'Edit note' do: [
				undoManager execute: (OPPropertyChangeCommand
						 viewModel: noteViewModel
						 selector: #text
						 oldValue: ''
						 newValue: 'Doc note') ].
		self deny: simulationGui session isStale description: 'Editing an OPNote must not mark simulation stale'.

		undoManager
			inTransactionLabeled: 'Remove note'
			do: [ undoManager execute: (OPRemoveModelElementCommand model: note projectController: diagramController projectController) ].
		self deny: simulationGui session isStale description: 'Removing an OPNote must not mark simulation stale' ] ensure: [
		simulationGui closed ]
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testButtonItemsAndDeterministicActions [

	| buttons buttonsByLabel playPauseButton stepRandomButton stepAllButton sourceShape targetShape |
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	self assert: simulationGui simulatorClass identicalTo: OPPetriNetSimulator.
	self assert: simulationGui supportsSavingState description: 'Petri net simulation GUI must advertise saving state'.
	self assert: simulationGui controlsPresenter showsDelayControl description: 'Step delay control must be shown'.

	buttons := simulationGui buttons.
	self assert: (buttons collect: #label as: Array) equals: #( 'Play (random)' 'Step (random)' 'Step (all)' 'Reset' 'Save state' ).

	buttonsByLabel := (buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
	playPauseButton := buttonsByLabel at: 'Play (random)'.
	stepRandomButton := buttonsByLabel at: 'Step (random)'.
	stepAllButton := buttonsByLabel at: 'Step (all)'.
	self assert: stepAllButton icon equals: (simulationGui iconNamed: #glamorousThrough).

	stepRandomButton performAction.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self assert: sourceShape displayedTokens equals: 2.
	self assert: targetShape displayedTokens equals: 1.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme simulationAccentColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme simulationAccentColor.

	(buttonsByLabel at: 'Save state') performAction.
	self assert: sourcePlace tokens equals: 2.
	self assert: targetPlace tokens equals: 1.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme inkColor.

	stepAllButton performAction.
	self assert: sourcePlace tokens equals: 2.
	self assert: targetPlace tokens equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 2.

	(buttonsByLabel at: 'Reset') performAction.
	self assert: sourcePlace tokens equals: 2.
	self assert: targetPlace tokens equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self assert: sourceShape displayedTokens equals: 2.
	self assert: targetShape displayedTokens equals: 1.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme inkColor.

	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	simulationGui diagramSimulator delay: 5000.
	playPauseButton performAction.
	self assert: simulationGui session isRunning description: 'Clicking Play (random) must start simulation playback'.
	self assert: playPauseButton label equals: 'Pause'.
	self deny: stepRandomButton isEnabled description: 'Step (random) button must disable while simulation is running'.
	self deny: stepAllButton isEnabled description: 'Step (all) button must disable while simulation is running'.

	playPauseButton performAction.
	self deny: simulationGui session isRunning description: 'Clicking Pause must stop simulation playback'.
	self assert: playPauseButton label equals: 'Play (random)'.
	self assert: stepRandomButton isEnabled description: 'Step (random) button must re-enable after pausing'.
	self assert: stepAllButton isEnabled description: 'Step (all) button must re-enable after pausing'
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testDefaultOverCapacityDialogWiringAndClosedSessionSafety [

	| dialog closedSession |
	sourcePlace
		capacity: 10;
		tokens: 5;
		capacity: 2.
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	self
		assert: simulationGui session overCapacityResolver isNotNil
		description: 'Petri net simulation GUI must wire an over-capacity resolver onto its session'.

	simulationGui session step.

	dialog := simulationGui newOverCapacitySaveDialogFor: { (simulationGui diagramSimulator simulatorOf: sourcePlace) }.
	self assert: dialog class identicalTo: OPPetriNetOverCapacitySaveDialog.
	dialog stub openModal willReturn: nil.
	(simulationGui stub newOverCapacitySaveDialogFor: Any) willReturn: dialog.

	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 5.
	self assert: targetPlace tokens equals: 0.
	self deny: diagramController undoManager canUndo description: 'Default cancel selection from modal dialog must not save state'.

	closedSession := simulationGui session.
	simulationGui close.
	simulationGui clearSimulationVisuals.
	closedSession saveState.
	self assert: sourcePlace tokens equals: 5
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testEnabledTransitionHighlightAndTwoPhaseStepAnimation [

	| transitionController transitionShape sourceShape targetShape originalBorderColor originalBorderWidth originalFill |
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	transitionController := diagramController controllerForModel: transition.
	transitionShape := transitionController roassalShape.
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
	originalBorderColor := transitionShape borderColor.
	originalBorderWidth := transitionShape border width.
	originalFill := transitionShape color.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	self assert: transitionShape borderColor equals: simulationGui diagramTheme successColor.
	self assert: transitionShape border width equals: 2.
	self assert: transitionShape color equals: originalFill.

	simulationGui animator liveAnimationChecker: [ :canvas | canvas isNotNil ].
	simulationGui session step.
	self assert: simulationGui animator activeAnimation class identicalTo: RSSequentialAnimation.
	self assert: simulationGui animator activeAnimation animations size equals: 2.
	self assert: transitionShape color equals: simulationGui diagramTheme simulationActorFillColor.

	simulationGui session step.
	simulationGui session step.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 3.
	self assert: transitionShape borderColor equals: simulationGui diagramTheme successColor.
	simulationGui animator completeImmediately.
	self assert: transitionShape borderColor equals: originalBorderColor.
	self assert: transitionShape border width equals: originalBorderWidth.
	self assert: transitionShape color equals: originalFill.
	self assert: sourceShape displayedTokens equals: 0.
	self assert: sourceShape tokenCircle color equals: Color transparent.
	self assert: targetShape displayedTokens equals: 3.
	self assert: targetShape tokenLabel text equals: '3'.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme simulationAccentColor.

	simulationGui close.
	simulationGui updateSimulationVisuals.
	self assert: transitionShape borderColor equals: originalBorderColor.
	self assert: transitionShape border width equals: originalBorderWidth.
	self assert: sourceShape displayedTokens equals: 3.
	self assert: sourceShape tokenLabel text equals: '3'.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape displayedTokens equals: 0.
	self assert: targetShape tokenCircle color equals: Color transparent
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testHideAndReshowPlacePreservesSimulatedTokensDisplay [

	| undoManager placeShape |
	diagramController showAllElements.
	simulationGui := OPPetriNetSimulationGUI new.
	simulationGui diagramController: diagramController.
	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	[
		simulationGui session step.
		placeShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		self assert: placeShape simulatedTokens equals: 2.
		self assert: placeShape displayedTokens equals: 2.

		undoManager := diagramController undoManager.
		undoManager
			inTransactionLabeled: 'Hide place'
			do: [ undoManager execute: (OPHideDiagramElementCommand model: sourcePlace diagramController: diagramController) ].
		self deny: simulationGui session isStale description: 'Hiding a place must not mark simulation stale'.

		undoManager undo.
		placeShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		self assert: placeShape simulatedTokens equals: 2.
		self assert: placeShape displayedTokens equals: 2.
		self
			assert: placeShape isShowingModifiedSimulatedTokens
			description: 'Re-showing a hidden place via undo must restore its simulated token display'.

		undoManager
			inTransactionLabeled: 'Hide place again'
			do: [ undoManager execute: (OPHideDiagramElementCommand model: sourcePlace diagramController: diagramController) ].
		undoManager
			inTransactionLabeled: 'Show place'
			do: [ undoManager execute: (OPShowDiagramElementCommand model: sourcePlace diagramController: diagramController) ].
		placeShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		self assert: placeShape simulatedTokens equals: 2.
		self assert: placeShape displayedTokens equals: 2 ] ensure: [ simulationGui closed ]
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testHighlightSelectionStepAndThemeSwitchNeverLeaveStuckColors [

	| transitionShape selectable lightTheme darkTheme |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	sourcePlace tokens: 1.
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	transitionShape := (diagramController controllerForModel: transition) roassalShape.
	selectable := transitionShape propertyAt: OPRSSelectable.

	OPDiagramTheme use: lightTheme during: [
			diagramController canvasPresenter refreshTheme.
			simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
			self assert: transitionShape borderColor equals: lightTheme successColor.

			"Order 1: Highlight -> Select -> Step disables transition -> Deselect"
			selectable announceHighlight: transitionShape source: diagramController canvas.
			self assert: transitionShape borderColor equals: lightTheme selectionColor.

			simulationGui session step.
			self assert: transitionShape borderColor equals: lightTheme selectionColor.
			self assert: transitionShape border width equals: 1.

			selectable announceUnHightlight: transitionShape source: diagramController canvas.
			self assert: transitionShape borderColor equals: lightTheme inkColor.
			simulationGui close.
			simulationGui := nil.

			"Order 2: Select -> Open Simulation -> Live Light-to-Dark switch -> Deselect -> Close"
			sourcePlace tokens: 1.
			selectable announceHighlight: transitionShape source: diagramController canvas.
			simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
			self assert: transitionShape borderColor equals: lightTheme selectionColor ].

	OPDiagramTheme use: darkTheme during: [
			diagramController canvasPresenter refreshTheme.
			simulationGui refreshTheme.
			self assert: transitionShape borderColor equals: darkTheme selectionColor.

			selectable announceUnHightlight: transitionShape source: diagramController canvas.
			self assert: transitionShape borderColor equals: darkTheme successColor.
			self assert: transitionShape border width equals: 2.

			simulationGui close.
			simulationGui := nil.
			self assert: transitionShape borderColor equals: darkTheme inkColor.
			self assert: transitionShape border width equals: 1 ]
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testMidSimulationModelEditAndCapacityReductionSurviveResetAndCloseWithoutCorruption [

	| undoManager sourceViewModel warningSignaled |
	sourcePlace
		capacity: 10;
		tokens: 5.
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	undoManager := diagramController undoManager.
	sourceViewModel := diagramController projectController viewModelRegistry viewModelFor: sourcePlace.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	simulationGui session step.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 4.
	self assert: sourcePlace tokens equals: 5.

	undoManager execute: (OPPropertyChangeCommand
			 viewModel: sourceViewModel
			 selector: #tokens
			 oldValue: 5
			 newValue: 2).
	self assert: sourcePlace tokens equals: 2.
	self assert: simulationGui session isStale description: 'Editing model tokens after stepping must mark session stale'.

	sourcePlace capacity: 2.
	warningSignaled := false.
	[
		simulationGui session reset.
		self deny: simulationGui session isStale description: 'Resetting stale simulation must reload cleanly from updated model'.
		self assert: sourcePlace tokens equals: 2.
		self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
		simulationGui close ]
		on: OPPetriNetPlaceOverCapacity
		do: [ :warning |
				warningSignaled := true.
				warning resume ].
	self deny: warningSignaled description: 'Reset and close must never write stale tokens to the model or signal over-capacity'.
	self assert: sourcePlace tokens equals: 2.

	undoManager undo.
	self assert: sourcePlace tokens equals: 5
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testPlaceShapeSimulatedTokensExcludedFromStonAndClearedOnRemoveRender [

	| sourceController sourceShape serialized |
	sourceController := diagramController showInDiagramModel: sourcePlace.
	sourceShape := sourceController diagramElement.
	sourceShape simulatedTokens: 7.
	self assert: sourceShape simulatedTokens equals: 7.
	self assert: sourceShape displayedTokens equals: 7.
	self assert: sourceShape tokenLabel text equals: '7'.

	serialized := STON toString: sourceShape.
	self
		deny: (serialized includesSubstring: 'simulatedTokens')
		description: 'Transient simulatedTokens slot must not serialize into STON'.

	sourceShape removeRender.
	self assert: sourceShape simulatedTokens identicalTo: nil.
	self assert: sourceShape displayedTokens equals: 3
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testReactivityOnDeleteUndoPropertyEditsAndStaleSaveStateGuard [

	| undoManager sourceViewModel sourceShape transitionShape saveStateButton reloadCount capacityEvents |
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	undoManager := diagramController undoManager.
	sourceViewModel := diagramController projectController viewModelRegistry viewModelFor: sourcePlace.
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.

	"capacity: announces OPModelChanged to owning Petri net"
	capacityEvents := OrderedCollection new.
	petriNet announcer when: OPModelChanged do: [ :ann | capacityEvents add: ann ] for: self.
	[ sourcePlace capacity: 10 ] ensure: [ petriNet announcer unsubscribe: self ].
	self assert: capacityEvents size equals: 1.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	reloadCount := 0.
	simulationGui session onReloaded: [
			reloadCount := reloadCount + 1.
			simulationGui handleReloaded ].

	"Connected transition delete and undo each coalesce into a single post-transaction reload"
	undoManager
		inTransactionLabeled: 'Remove Transition'
		do: [ undoManager execute: (OPRemoveModelElementCommand model: transition diagramController: diagramController) ].
	self assert: reloadCount equals: 1.
	self deny: simulationGui session isStale description: 'Unstepped delete must auto-reload without becoming stale'.

	undoManager undo.
	self assert: reloadCount equals: 2.
	transitionShape := (diagramController controllerForModel: transition) roassalShape.
	self assert: transitionShape borderColor equals: simulationGui diagramTheme successColor.

	"Unstepped property edit (tokens) auto-reloads simulator and canvas"
	undoManager execute: (OPPropertyChangeCommand
			 viewModel: sourceViewModel
			 selector: #tokens
			 oldValue: 3
			 newValue: 4).
	self assert: reloadCount equals: 3.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 4.
	self assert: sourceShape displayedTokens equals: 4.

	"Step once -> saveState does not mark stale or reload, and returns session to unstepped baseline"
	simulationGui session step.
	self assert: simulationGui session hasStepped description: 'Stepping must mark Petri net session as stepped'.
	simulationGui session saveState.
	self assert: reloadCount equals: 3.
	self deny: simulationGui session isStale description: 'Self-initiated saveState must not mark session stale'.
	self deny: simulationGui session hasStepped description: 'Completed saveState must reset hasStepped'.

	"Step again, then lower capacity -> marks stale and disables Save state"
	simulationGui session step.
	saveStateButton := simulationGui buttons detect: [ :each | each label = 'Save state' ].
	sourcePlace capacity: 2.
	self assert: simulationGui session isStale description: 'Lowering capacity after step must mark session stale'.
	self deny: saveStateButton isEnabled description: 'Save state button must be disabled while session is stale'.
	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 3.

	"Clicking Reset while stale reloads simulator and re-enables Save state"
	simulationGui session reset.
	self deny: simulationGui session isStale description: 'Reset must reload stale Petri net simulation'.
	self assert: saveStateButton isEnabled description: 'Save state button must re-enable after reload'.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 3
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testSaveStateCreatesSingleUndoableTransactionAndSupportsUndoRedoAndNoOpWhenUnchanged [

	| undoManager sourceShape targetShape |
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
	undoManager := diagramController undoManager.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	simulationGui session saveState.
	self deny: undoManager canUndo description: 'Save state with no changed places must not create an empty undo entry'.

	simulationGui session step.
	simulationGui session step.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 2.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.

	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 1.
	self assert: targetPlace tokens equals: 2.
	self assert: undoManager undoStack size equals: 1.
	self assert: undoManager undoStack last description equals: 'Save simulation state'.
	self deny: simulationGui session isStale description: 'Self-initiated saveState must not mark session stale'.
	self deny: simulationGui session hasStepped description: 'Save state must reset session back to unstepped baseline'.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenLabel color equals: simulationGui diagramTheme textColor.

	simulationGui session saveState.
	self assert: undoManager undoStack size equals: 1.

	"Undoing Save state while unstepped auto-reloads simulation and canvas back to restored model tokens"
	undoManager undo.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 3.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 0.
	self assert: sourceShape displayedTokens equals: 3.
	self assert: targetShape displayedTokens equals: 0.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: Color transparent.

	undoManager redo.
	self assert: sourcePlace tokens equals: 1.
	self assert: targetPlace tokens equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 2.
	self assert: sourceShape displayedTokens equals: 1.
	self assert: targetShape displayedTokens equals: 2.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme inkColor.

	undoManager undo.
	simulationGui close.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: sourceShape displayedTokens equals: 3.
	self assert: targetShape displayedTokens equals: 0
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testSaveStateOverCapacityResolutionCancelClampSaveOverCapacityAndHeadlessDefault [

	| undoManager sourceShape targetShape resolvedPlaces |
	sourcePlace
		capacity: 10;
		tokens: 5;
		capacity: 2.
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
	undoManager := diagramController undoManager.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	simulationGui session step.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 4.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.

	"Headless nil resolver defaults safely to #cancel"
	simulationGui session overCapacityResolver: nil.
	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 5.
	self assert: targetPlace tokens equals: 0.
	self deny: undoManager canUndo description: 'Nil resolver must cancel over-capacity save without creating undo entry'.

	"Explicit #cancel reports over-capacity places and leaves model and simulator untouched"
	resolvedPlaces := nil.
	simulationGui session overCapacityResolver: [ :places |
			resolvedPlaces := places.
			#cancel ].
	simulationGui session saveState.
	self assert: resolvedPlaces size equals: 1.
	self assert: resolvedPlaces first model identicalTo: sourcePlace.
	self assert: sourcePlace tokens equals: 5.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 4.
	self deny: undoManager canUndo description: 'Cancel must not modify model or undo stack'.

	"#saveOverCapacity saves tokens > capacity cleanly and supports Undo/Redo without warning popups"
	simulationGui session overCapacityResolver: [ :places | #saveOverCapacity ].
	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 4.
	self assert: targetPlace tokens equals: 1.
	self assert: undoManager undoStack size equals: 1.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.

	undoManager undo.
	self assert: sourcePlace tokens equals: 5.
	self assert: targetPlace tokens equals: 0.
	undoManager redo.
	self assert: sourcePlace tokens equals: 4.
	self assert: targetPlace tokens equals: 1.
	undoManager undo.
	self assert: sourcePlace tokens equals: 5.
	self assert: targetPlace tokens equals: 0.

	"Step again before testing #clamp since undo auto-reloaded simulator back to (5, 0)"
	simulationGui session step.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 4.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.

	"#clamp clamps over-capacity places to capacity, updates simulator and canvas, and records one undoable transaction"
	simulationGui session overCapacityResolver: [ :places | #clamp ].
	simulationGui session saveState.
	self assert: sourcePlace tokens equals: 2.
	self assert: targetPlace tokens equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: sourceShape displayedTokens equals: 2.
	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme inkColor.
	self assert: undoManager undoStack size equals: 1.

	"Clamping when clamped value already matches model produces no empty undo entry while syncing simulator"
	(simulationGui diagramSimulator simulatorOf: sourcePlace) petriNetTokens: 4.
	simulationGui updateSimulationVisuals.
	self assert: sourceShape displayedTokens equals: 4.
	simulationGui session saveState.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: sourceShape displayedTokens equals: 2.
	self assert: undoManager undoStack size equals: 1
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testSaveStateWhilePlayingKeepsNormalSaveRunningAndPausesBeforeOverCapacityModal [

	| waitingSemaphore releaseSemaphore wasRunningDuringResolver resolverCalled |
	diagramController showAllElements.
	simulationGui := OPPetriNetSimulationGUI new.
	simulationGui diagramController: diagramController.
	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	releaseSemaphore := nil.
	[ "Conflict-free Save state keeps continuous playback running"
		waitingSemaphore := Semaphore new.
		releaseSemaphore := Semaphore new.
		simulationGui diagramSimulator stepCycleWaiter: [ :elapsedMs :delayMs :waitSemaphore |
				waitingSemaphore signal.
				releaseSemaphore waitTimeoutSeconds: 2.
				waitSemaphore waitTimeoutMilliseconds: 5000 ].
		simulationGui session play.
		self deny: (waitingSemaphore waitTimeoutSeconds: 2) description: 'Playback must execute initial step and enter waiter'.
		self assert: simulationGui session isRunning description: 'Playback must be active before conflict-free Save state'.
		simulationGui session saveState.
		self assert: sourcePlace tokens equals: 2.
		self
			assert: simulationGui session isRunning
			description: 'Conflict-free Save state must allow continuous playback to keep running'.
		releaseSemaphore signal.
		simulationGui session pause.
		self deny: simulationGui session isRunning description: 'Playback must stop cleanly after pause'.

		"Over-capacity Save state pauses playback before invoking the modal resolver"
		sourcePlace capacity: 1.
		simulationGui session reload.
		waitingSemaphore := Semaphore new.
		releaseSemaphore := Semaphore new.
		simulationGui diagramSimulator stepCycleWaiter: [ :elapsedMs :delayMs :waitSemaphore |
				waitingSemaphore signal.
				releaseSemaphore waitTimeoutSeconds: 2.
				waitSemaphore waitTimeoutMilliseconds: 5000 ].
		simulationGui session play.
		self deny: (waitingSemaphore waitTimeoutSeconds: 2) description: 'Playback must enter waiter with over-capacity place'.
		(simulationGui diagramSimulator simulatorOf: sourcePlace) petriNetTokens: 3.
		wasRunningDuringResolver := nil.
		resolverCalled := false.
		simulationGui session overCapacityResolver: [ :overCapacitySimulators |
				resolverCalled := true.
				wasRunningDuringResolver := simulationGui session isRunning.
				#clamp ].
		simulationGui session saveState.
		releaseSemaphore signal.
		self assert: resolverCalled description: 'Over-capacity Save state must invoke the over-capacity resolver'.
		self deny: wasRunningDuringResolver description: 'Over-capacity Save state must pause playback before opening the modal dialog'.
		self deny: simulationGui session isRunning description: 'Playback must remain paused after over-capacity modal save'.
		self assert: sourcePlace tokens equals: 1 ] ensure: [
			releaseSemaphore ifNotNil: [ releaseSemaphore signal ].
			simulationGui closed ]
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testSimulationCommandActivationAndExecution [

	| activation toolContext command |
	activation := OPPetriNetSimulationCommand modelMenuActivation.
	self assert: activation class identicalTo: OPModelMenuActivation.

	editor instVarNamed: #diagramController put: diagramController.
	toolContext := CmdSimpleToolContext for: editor.
	command := OPPetriNetSimulationCommand new.
	self assert: command defaultMenuItemName equals: 'Simulation'.
	self assert: command defaultMenuIconName equals: #glamorousSpawn.

	command
		readParametersFromContext: toolContext;
		prepareFullExecutionInContext: toolContext;
		execute.

	simulationGui := OPPetriNetSimulationGUI allInstances
		                 detect: [ :eachGui | eachGui isOpen and: [ eachGui diagramController == diagramController ] ]
		                 ifNone: [ self fail: 'Executing OPPetriNetSimulationCommand must open OPPetriNetSimulationGUI' ].
	self assert: simulationGui diagramModel identicalTo: petriNet
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testStaleEditRestoresLiveTokensAndReshowWhileStaleDoesNotRepaintSimulatedTokens [

	| undoManager sourceViewModel sourceShape targetShape reshownShape |
	diagramController showAllElements.
	simulationGui := OPPetriNetSimulationGUI new.
	simulationGui diagramController: diagramController.
	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	[
		simulationGui session step.
		sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
		self assert: sourceShape displayedTokens equals: 2.
		self assert: targetShape displayedTokens equals: 1.

		undoManager := diagramController undoManager.
		sourceViewModel := diagramController projectController viewModelRegistry viewModelFor: sourcePlace.
		undoManager execute: (OPPropertyChangeCommand
				 viewModel: sourceViewModel
				 selector: #tokens
				 oldValue: 3
				 newValue: 5).

		self assert: simulationGui session isStale description: 'Editing place tokens after step must mark session stale'.
		self assert: sourceShape simulatedTokens identicalTo: nil.
		self assert: sourceShape displayedTokens equals: 5.
		self assert: sourceShape tokenLabel text equals: '5'.
		self assert: sourceShape tokenCircle color equals: sourceShape diagramTheme inkColor.
		self assert: targetShape simulatedTokens identicalTo: nil.
		self assert: targetShape displayedTokens equals: 0.
		self assert: targetShape tokenCircle color equals: Color transparent.

		undoManager
			inTransactionLabeled: 'Hide place while stale'
			do: [ undoManager execute: (OPHideDiagramElementCommand model: sourcePlace diagramController: diagramController) ].
		undoManager
			inTransactionLabeled: 'Show place while stale'
			do: [ undoManager execute: (OPShowDiagramElementCommand model: sourcePlace diagramController: diagramController) ].
		reshownShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		self assert: reshownShape simulatedTokens identicalTo: nil.
		self assert: reshownShape displayedTokens equals: 5.
		self assert: reshownShape tokenCircle color equals: reshownShape diagramTheme inkColor ] ensure: [ simulationGui closed ]
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testStepAllFiresAllEnabledTransitionsAndRestoresDefaultStepping [

	| secondSourcePlace secondTargetPlace secondTransition buttonsByLabel stepAllButton stepRandomButton |
	secondSourcePlace := (OPPetriNetPTPlace named: 'P3')
		                     tokens: 3;
		                     yourself.
	secondTargetPlace := OPPetriNetPTPlace named: 'P4'.
	secondTransition := OPPetriNetTransition named: 'T2'.
	petriNet
		add: secondSourcePlace;
		add: secondTargetPlace;
		add: secondTransition;
		add: (OPPetriNetNormalArc from: secondSourcePlace to: secondTransition);
		add: (OPPetriNetNormalArc from: secondTransition to: secondTargetPlace).
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	buttonsByLabel := (simulationGui buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
	stepAllButton := buttonsByLabel at: 'Step (all)'.
	stepRandomButton := buttonsByLabel at: 'Step (random)'.

	stepAllButton performAction.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: secondSourcePlace tokens equals: 3.
	self assert: secondTargetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: secondSourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: secondTargetPlace) equals: 1.

	stepRandomButton performAction.
	self
		assert: (simulationGui diagramSimulator tokensOf: targetPlace) + (simulationGui diagramSimulator tokensOf: secondTargetPlace)
		equals: 3.
	self
		assert: (simulationGui diagramSimulator tokensOf: sourcePlace) + (simulationGui diagramSimulator tokensOf: secondSourcePlace)
		equals: 3.

	simulationGui close.
	self assert: targetPlace tokens + secondTargetPlace tokens equals: 0.
	self assert: sourcePlace tokens + secondSourcePlace tokens equals: 6.
	simulationGui stepAll.
	self assert: targetPlace tokens + secondTargetPlace tokens equals: 0.
	self assert: sourcePlace tokens + secondSourcePlace tokens equals: 6
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testStepIgnoresHiddenAndUnrenderedElementsSafely [

	| transitionController |
	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	simulationGui animator liveAnimationChecker: [ :canvas | canvas isNotNil ].

	simulationGui session step.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self assert: simulationGui animator activeAnimation identicalTo: nil.

	diagramController showInDiagramModel: sourcePlace.
	diagramController showInDiagramModel: targetPlace.
	transitionController := diagramController showInDiagramModel: transition.
	transitionController removeRender.

	simulationGui session step.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 2.
	self assert: transitionController roassalShape identicalTo: nil
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testSteppingDoesNotMutateModelOrProjectMementoOrUndoStack [

	| mementoBefore mementoAfter sourceShape targetShape |
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
	mementoBefore := diagramController projectController modelMementoFor: petriNet.

	simulationGui := OPPetriNetSimulationGUI diagramController: diagramController.
	simulationGui session step.

	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self deny: diagramController undoManager canUndo description: 'Simulation stepping must not push entries onto undo stack'.

	mementoAfter := diagramController projectController modelMementoFor: petriNet.
	self assert: mementoAfter model identicalTo: mementoBefore model.
	self assert: (mementoAfter model places detect: [ :each | each name = 'P1' ]) tokens equals: 3.
	self assert: (mementoAfter model places detect: [ :each | each name = 'P2' ]) tokens equals: 0.

	self assert: sourceShape tokenCircle color equals: simulationGui diagramTheme simulationAccentColor.
	self assert: sourceShape tokenLabel color equals: simulationGui diagramTheme simulationAccentColor.
	self assert: targetShape tokenCircle color equals: simulationGui diagramTheme simulationAccentColor
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testTransitionShapeHighlightPlayClickAndUnhighlight [

	| secondSourcePlace secondTargetPlace secondTransition transitionController transitionDiagramElement transitionShape secondTransitionShape sourceShape targetShape originalColor originalBorderWidth selectableInteraction transitionHelper playIcon canvasShapes windowsCountAfterFirstClick theme |
	secondSourcePlace := (OPPetriNetPTPlace named: 'P3')
		                     tokens: 2;
		                     yourself.
	secondTargetPlace := OPPetriNetPTPlace named: 'P4'.
	secondTransition := OPPetriNetTransition named: 'T2'.
	petriNet
		add: secondSourcePlace;
		add: secondTargetPlace;
		add: secondTransition;
		add: (OPPetriNetNormalArc from: secondSourcePlace to: secondTransition);
		add: (OPPetriNetNormalArc from: secondTransition to: secondTargetPlace).
	petriNet elements do: [ :eachElement | diagramController showInDiagramModel: eachElement ].

	transitionController := diagramController controllerForModel: transition.
	transitionDiagramElement := transitionController diagramElement.
	transitionShape := transitionDiagramElement roassalShape.
	secondTransitionShape := (diagramController controllerForModel: secondTransition) roassalShape.
	sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
	targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
	originalColor := transitionShape color.
	originalBorderWidth := transitionShape border width.
	selectableInteraction := transitionShape propertyAt: OPRSSelectable.
	transitionHelper := transitionDiagramElement instVarNamed: #transitionHelper.
	playIcon := transitionDiagramElement instVarNamed: #icon.

	selectableInteraction doHighlight: transitionShape.
	canvasShapes := diagramController canvas shapes.
	self assertCollection: canvasShapes includesAll: {
			transitionHelper.
			playIcon }.

	transitionHelper announce: RSMouseLeftClick new.
	simulationGui := OPPetriNetSimulationGUI allInstances
		                 detect: [ :eachGui | eachGui isOpen and: [ eachGui diagramController == diagramController ] ]
		                 ifNone: [ self fail: 'Clicking play icon on transition shape must open OPPetriNetSimulationGUI' ].
	theme := simulationGui diagramTheme.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: secondSourcePlace) equals: 2.
	self assert: (simulationGui diagramSimulator tokensOf: secondTargetPlace) equals: 0.
	self assert: sourceShape displayedTokens equals: 2.
	self assert: targetShape displayedTokens equals: 1.
	self assert: transitionShape borderColor equals: theme selectionColor.
	self assert: transitionShape border width equals: 2.
	self assert: secondTransitionShape borderColor equals: theme successColor.

	simulationGui animator liveAnimationChecker: [ :canvas | canvas isNotNil ].
	windowsCountAfterFirstClick := self currentWorld submorphs count: [ :eachMorph | eachMorph isSystemWindow ].
	transitionHelper announce: RSMouseLeftClick new.
	self assert: (self currentWorld submorphs count: [ :eachMorph | eachMorph isSystemWindow ]) equals: windowsCountAfterFirstClick.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 1.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 2.
	self assert: transitionShape color equals: theme simulationActorFillColor.

	transitionHelper announce: RSMouseLeftClick new.
	simulationGui animator completeImmediately.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 3.

	transitionHelper announce: RSMouseLeftClick new.
	self assert: (simulationGui diagramSimulator tokensOf: sourcePlace) equals: 0.
	self assert: (simulationGui diagramSimulator tokensOf: targetPlace) equals: 3.

	selectableInteraction doUnhighlight: transitionShape.
	canvasShapes := diagramController canvas shapes.
	self denyCollection: canvasShapes includesAny: {
			transitionHelper.
			playIcon }.
	self assert: transitionShape borderColor equals: theme inkColor.

	simulationGui close.
	self assert: sourcePlace tokens equals: 3.
	self assert: targetPlace tokens equals: 0.
	self assert: sourceShape displayedTokens equals: 3.
	self assert: targetShape displayedTokens equals: 0.
	self assert: transitionShape color equals: originalColor.
	self assert: transitionShape borderColor equals: theme inkColor.
	self assert: transitionShape border width equals: originalBorderWidth.
	self assert: secondTransitionShape borderColor equals: theme inkColor
]

{ #category : 'tests' }
OPPetriNetSimulationGUITest >> testWithoutHighlightsDoSuspendsSimulatedTokensAndRestoresAfterExport [

	| sourceShape targetShape |
	diagramController showAllElements.
	simulationGui := OPPetriNetSimulationGUI new.
	simulationGui diagramController: diagramController.
	simulationGui session uiDispatcher: [ :aBlock | aBlock value ].
	[
		simulationGui session step.
		sourceShape := (diagramController controllerForModel: sourcePlace) diagramElement.
		targetShape := (diagramController controllerForModel: targetPlace) diagramElement.
		sourceShape resumeSimulatedTokens.
		self deny: sourceShape isSimulatedTokensSuspended description: 'Resuming unsuspended place shape must be an idempotent no-op'.
		self assert: sourceShape displayedTokens equals: 2.
		self assert: sourceShape tokenCircle color equals: sourceShape diagramTheme simulationAccentColor.
		self assert: targetShape displayedTokens equals: 1.

		diagramController withoutHighlightsDo: [
				diagramController withoutHighlightsDo: [
						self assert: sourceShape displayedTokens equals: 3.
						self assert: sourceShape tokenLabel text equals: '3'.
						self
							deny: sourceShape isShowingModifiedSimulatedTokens
							description: 'Export suspension must suppress simulated token highlight flag'.
						self assert: sourceShape tokenCircle color equals: sourceShape diagramTheme inkColor.
						self assert: sourceShape tokenLabel color equals: sourceShape diagramTheme textColor.
						self assert: targetShape displayedTokens equals: 0.
						self assert: targetShape tokenCircle color equals: Color transparent ].
				self assert: sourceShape displayedTokens equals: 3 ].

		self assert: sourceShape displayedTokens equals: 2.
		self assert: sourceShape tokenLabel text equals: '2'.
		self
			assert: sourceShape isShowingModifiedSimulatedTokens
			description: 'Exiting export suspension must restore simulated token highlight flag'.
		self assert: sourceShape tokenCircle color equals: sourceShape diagramTheme simulationAccentColor.
		self assert: targetShape displayedTokens equals: 1.
		self assert: targetShape tokenCircle color equals: targetShape diagramTheme simulationAccentColor ] ensure: [
		simulationGui closed ]
]
