"
Simulator component for Petri Net places.
Manages runtime token state, capacity validation, and token consumption/production during net execution.
"
Class {
	#name : 'OPPetriNetPlaceSimulator',
	#superclass : 'OPPetriNetNodeSimulator',
	#instVars : [
		'petriNetTokens'
	],
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'integer tokens' }
OPPetriNetPlaceSimulator >> addPetriNetTokens: anInteger [
	self petriNetTokens: self petriNetTokens + anInteger
]

{ #category : 'testing' }
OPPetriNetPlaceSimulator >> canReceivePetriNetTokens: anAmount [
	^ self petriNetTokens + anAmount <= self capacity
]

{ #category : 'testing' }
OPPetriNetPlaceSimulator >> canSendPetriNetTokens: anAmount [
	^ self petriNetTokens >= anAmount
]

{ #category : 'integer tokens' }
OPPetriNetPlaceSimulator >> capacity [
	^ self model capacity
]

{ #category : 'initialization' }
OPPetriNetPlaceSimulator >> initialize [

	super initialize.
	petriNetTokens := 0
]

{ #category : 'testing' }
OPPetriNetPlaceSimulator >> isSimulable [
	^ false
]

{ #category : 'testing' }
OPPetriNetPlaceSimulator >> isSteppable [
	^ false
]

{ #category : 'actions' }
OPPetriNetPlaceSimulator >> loadState [
	"Reloads runtime token count from the live place model without mutating the model."

	super loadState.
	petriNetTokens := self model tokens
]

{ #category : 'accessing' }
OPPetriNetPlaceSimulator >> model: aPlace [

	super model: aPlace.
	petriNetTokens := aPlace tokens
]

{ #category : 'integer tokens' }
OPPetriNetPlaceSimulator >> petriNetTokens [

	^ petriNetTokens
]

{ #category : 'integer tokens' }
OPPetriNetPlaceSimulator >> petriNetTokens: anInteger [

	self assert: anInteger >= 0 description: 'Amount of tokens cannot be negative'.
	petriNetTokens := anInteger
]

{ #category : 'integer tokens' }
OPPetriNetPlaceSimulator >> removePetriNetTokens: anInteger [
	self petriNetTokens: self petriNetTokens - anInteger
]
