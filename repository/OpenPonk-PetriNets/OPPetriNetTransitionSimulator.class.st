"
Simulator component for Petri Net transitions.
Evaluates enabling conditions and coordinates token movement across incoming and outgoing arcs when firing.
"
Class {
	#name : 'OPPetriNetTransitionSimulator',
	#superclass : 'OPPetriNetNodeSimulator',
	#instVars : [
		'firing'
	],
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> areIncomingArcsEnabled [

	| requiredByPlace |
	(incoming allSatisfy: #isEnabled) ifFalse: [ ^ false ].
	requiredByPlace := IdentityDictionary new.
	incoming do: [ :eachArc |
			eachArc transferredTokens > 0 ifTrue: [
				requiredByPlace at: eachArc source put: (requiredByPlace at: eachArc source ifAbsent: [ 0 ]) + eachArc transferredTokens ] ].
	^ requiredByPlace associations allSatisfy: [ :eachEntry | eachEntry key canSendPetriNetTokens: eachEntry value ]
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> areOutgoingArcsEnabled [

	| producedByPlace |
	(outgoing allSatisfy: #isEnabled) ifFalse: [ ^ false ].
	producedByPlace := IdentityDictionary new.
	outgoing do: [ :eachArc |
		producedByPlace at: eachArc target put: (producedByPlace at: eachArc target ifAbsent: [ 0 ]) + eachArc transferredTokens ].
	^ producedByPlace associations allSatisfy: [ :eachEntry | eachEntry key canReceivePetriNetTokens: eachEntry value ]
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> canReceivePetriNetTokens: anAmount [
	^ true
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> canSendPetriNetTokens: anAmount [
	^ true
]

{ #category : 'actions' }
OPPetriNetTransitionSimulator >> fire [
	self step
]

{ #category : 'actions' }
OPPetriNetTransitionSimulator >> fireIncoming [

	self isEnabled ifFalse: [ ^ self ].
	firing := true.
	self incomingDo: [ :eachArc | eachArc isResetArc ifFalse: [ eachArc handleFire ] ].
	self incomingDo: [ :eachArc | eachArc isResetArc ifTrue: [ eachArc handleFire ] ]
]

{ #category : 'actions' }
OPPetriNetTransitionSimulator >> fireOutgoing [
	firing
		ifFalse: [ ^ self ].
	self outgoingDo: [ :arc | arc handleFire ].
	firing := false
]

{ #category : 'initialization' }
OPPetriNetTransitionSimulator >> initialize [
	super initialize.
	firing := false
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> isEnabled [
	"can be fired?"

	^ self areIncomingArcsEnabled and: [ self areOutgoingArcsEnabled ]
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> isSimulable [
	^ true
]

{ #category : 'testing' }
OPPetriNetTransitionSimulator >> isSteppable [
	^ self isEnabled
]

{ #category : 'initialization' }
OPPetriNetTransitionSimulator >> setDefaultStepping [
	"sets default stepping settings"

	super setDefaultStepping.
	self
		resetActions;
		addAction: [ :item | item fireIncoming ];
		addAction: [ :item | item fireOutgoing ]
]
