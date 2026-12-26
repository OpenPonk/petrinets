"
Simulation GUI presenter for Petri Net diagrams. Composes modular random-playback, single-step, step-all, reset, and save-state controls on top of the shared simulation session and flashes fired transitions via the diagram highlighter without mutating persistent styles.
"
Class {
	#name : 'OPPetriNetSimulationGUI',
	#superclass : 'OPSimulationGUI',
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> buttonItems [

	| stepAllButton |
	stepAllButton := self
		                 newButtonLabeled: 'Step (all)'
		                 iconName: #glamorousThrough
		                 help: 'Step all enabled elements once'
		                 action: [ self stepAll ].
	controlsPresenter registerStepButton: stepAllButton.
	^ {
		  (self
			   newPlayPauseButtonLabeled: 'Play (random)'
			   pauseLabel: 'Pause'
			   playHelp: 'Play random steps continuously'
			   pauseHelp: 'Pause stepping').
		  (self
			   newStepButtonLabeled: 'Step (random)'
			   help: 'Step random element once'
			   action: [ self session ifNotNil: [ :activeSession | activeSession step ] ]).
		  stepAllButton.
		  self newResetButton.
		  self newSaveStateButton }
]

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> clearSimulationVisuals [

	super clearSimulationVisuals.
	(diagramController isNil or: [ diagramSimulator isNil ]) ifTrue: [ ^ self ].
	diagramSimulator placeSimulators do: [ :eachPlaceSimulator |
			diagramController
				controllerForModel: eachPlaceSimulator model
				ifFound: [ :placeController | placeController diagramElement ifExists: [ :placeShape | placeShape clearSimulatedTokens ] ] ]
]

{ #category : 'private - updating' }
OPPetriNetSimulationGUI >> connectSessionCallbacks [

	super connectSessionCallbacks.
	session overCapacityResolver: [ :overCapacitySimulators | self promptOverCapacitySaveFor: overCapacitySimulators ]
]

{ #category : 'accessing' }
OPPetriNetSimulationGUI >> diagramTheme [

	diagramController ifNil: [ ^ OPDiagramTheme current ].
	^ diagramController diagramElement ifExists: [ :diagram | diagram diagramTheme ] else: [ OPDiagramTheme current ]
]

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> handleElementRendered: aController [

	(diagramSimulator isNil or: [ session isNotNil and: [ session isStale ] ]) ifTrue: [ ^ self ].
	diagramSimulator placeSimulators
		detect: [ :eachPlaceSimulator | eachPlaceSimulator model == aController model ]
		ifFound: [ :placeSimulator |
			aController diagramElement ifExists: [ :placeShape | placeShape simulatedTokens: placeSimulator petriNetTokens ] ]
]

{ #category : 'private - updating' }
OPPetriNetSimulationGUI >> newOverCapacitySaveDialogFor: aPlaceSimulatorCollection [

	^ OPPetriNetOverCapacitySaveDialog overCapacityPlaces: aPlaceSimulatorCollection
]

{ #category : 'private - updating' }
OPPetriNetSimulationGUI >> promptOverCapacitySaveFor: aPlaceSimulatorCollection [

	| dialog |
	dialog := self newOverCapacitySaveDialogFor: aPlaceSimulatorCollection.
	dialog openModal.
	^ dialog selectedAction
]

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> sessionClass [

	^ OPPetriNetSimulationSession
]

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> simulatorClass [
	^ OPPetriNetSimulator
]

{ #category : 'actions' }
OPPetriNetSimulationGUI >> stepAll [

	self session ifNotNil: [ :activeSession |
			| simulator |
			simulator := activeSession diagramSimulator.
			simulator setSteppingAll.
			[ activeSession step ] ensure: [ simulator setDefaultStepping ] ]
]

{ #category : 'testing' }
OPPetriNetSimulationGUI >> supportsSavingState [

	^ true
]

{ #category : 'private - updating' }
OPPetriNetSimulationGUI >> updateSimulatedPlaceShapes [

	diagramSimulator placeSimulators do: [ :eachPlaceSimulator |
			diagramController controllerForModel: eachPlaceSimulator model ifFound: [ :placeController |
				placeController diagramElement ifExists: [ :placeShape | placeShape simulatedTokens: eachPlaceSimulator petriNetTokens ] ] ]
]

{ #category : 'private - hooks' }
OPPetriNetSimulationGUI >> updateSimulationVisuals [

	(diagramController isNil or: [ diagramSimulator isNil or: [ highlighter isNil ] ]) ifTrue: [ ^ self ].
	highlighter replaceHighlightsDuring: [
			diagramSimulator simulableElementsDo: [ :eachElement |
					eachElement isSteppable ifTrue: [
						highlighter highlightStrokeOfModel: eachElement model color: self diagramTheme successColor width: 2 ] ] ].
	self updateSimulatedPlaceShapes
]
