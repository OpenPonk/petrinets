"
Simulation session for Petri Net diagrams that persists decoupled simulated place markings back into the model as a single undoable transaction, delegating over-capacity conflicts to a configurable resolver.
"
Class {
	#name : 'OPPetriNetSimulationSession',
	#superclass : 'OPSimulationSession',
	#instVars : [
		'overCapacityResolver'
	],
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'private' }
OPPetriNetSimulationSession >> applyOverCapacityResolutionFor: overCapacitySimulators [

	| resolution |
	resolution := self resolveOverCapacityFor: overCapacitySimulators.
	resolution = #clamp ifTrue: [
			overCapacitySimulators do: [ :eachPlaceSimulator | eachPlaceSimulator petriNetTokens: eachPlaceSimulator capacity ].
			^ true ].
	^ resolution = #saveOverCapacity
]

{ #category : 'private' }
OPPetriNetSimulationSession >> changedPlaceSimulators [

	^ diagramSimulator placeSimulators select: [ :eachPlaceSimulator |
		  eachPlaceSimulator petriNetTokens ~= eachPlaceSimulator model tokens ]
]

{ #category : 'private' }
OPPetriNetSimulationSession >> commitTokenChanges: aPlaceSimulatorCollection [

	| undoManager viewModelRegistry |
	undoManager := diagramController undoManager.
	viewModelRegistry := diagramController projectController viewModelRegistry.
	undoManager inTransactionLabeled: 'Save simulation state' do: [
			aPlaceSimulatorCollection do: [ :eachPlaceSimulator |
					| place viewModel |
					place := eachPlaceSimulator model.
					viewModel := viewModelRegistry viewModelFor: place.
					undoManager execute: (OPPetriNetPlaceTokensChangeCommand
							 viewModel: viewModel
							 selector: #tokens
							 oldValue: place tokens
							 newValue: eachPlaceSimulator petriNetTokens) ] ]
]

{ #category : 'accessing' }
OPPetriNetSimulationSession >> overCapacityResolver [

	^ overCapacityResolver
]

{ #category : 'accessing' }
OPPetriNetSimulationSession >> overCapacityResolver: aBlockOrNil [

	overCapacityResolver := aBlockOrNil
]

{ #category : 'private' }
OPPetriNetSimulationSession >> resolveOverCapacityFor: aPlaceSimulatorCollection [

	overCapacityResolver ifNil: [ ^ #cancel ].
	^ overCapacityResolver value: aPlaceSimulatorCollection
]

{ #category : 'actions' }
OPPetriNetSimulationSession >> saveState [

	| changedSimulators overCapacitySimulators |
	self isStale ifTrue: [ ^ self ].
	self invokeCallback: #cancelVisuals.
	diagramSimulator ifNil: [ ^ self ].
	changedSimulators := self changedPlaceSimulators.
	changedSimulators ifEmpty: [ ^ self ].
	overCapacitySimulators := changedSimulators select: [ :eachPlaceSimulator |
		                          eachPlaceSimulator petriNetTokens > eachPlaceSimulator capacity ].
	overCapacitySimulators isNotEmpty ifTrue: [
			self pause.
			(self applyOverCapacityResolutionFor: overCapacitySimulators) ifFalse: [ ^ self ].
			changedSimulators := self changedPlaceSimulators ].
	changedSimulators isNotEmpty ifTrue: [ self withoutModelChangeReactionDo: [ self commitTokenChanges: changedSimulators ] ].
	self finishSaveState
]
