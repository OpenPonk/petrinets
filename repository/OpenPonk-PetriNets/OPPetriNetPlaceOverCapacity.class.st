"
Warning signaled when a Petri Net place exceeds its defined token capacity during simulation or modeling.
"
Class {
	#name : 'OPPetriNetPlaceOverCapacity',
	#superclass : 'Warning',
	#instVars : [
		'place'
	],
	#category : 'OpenPonk-PetriNets-Models',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Models'
}

{ #category : 'signalling' }
OPPetriNetPlaceOverCapacity class >> signalPlace: aPlace [
	self new
		place: aPlace;
		signal
]

{ #category : 'accessing' }
OPPetriNetPlaceOverCapacity >> messageText [

	| placeName |
	messageText ifNotNil: [ ^ messageText ].
	place ifNil: [ ^ 'Place tokens exceed capacity' ].
	placeName := (place name isNil or: [ place name trimBoth isEmpty ])
		             ifTrue: [ 'unnamed' ]
		             ifFalse: [ place name ].
	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Place '.
			  stream nextPutAll: placeName.
			  stream nextPutAll: ' tokens exceed capacity ('.
			  stream print: place capacity.
			  stream nextPut: $) ]
]

{ #category : 'accessing' }
OPPetriNetPlaceOverCapacity >> place [
	^ place
]

{ #category : 'accessing' }
OPPetriNetPlaceOverCapacity >> place: aPlace [
	place := aPlace
]
