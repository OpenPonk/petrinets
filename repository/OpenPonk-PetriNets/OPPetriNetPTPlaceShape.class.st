"
Diagram element representing a Place/Transition (PT) place.
Manages the rendering details of its underlying Roassal shape, including token text labels and token circle layouts.
"
Class {
	#name : 'OPPetriNetPTPlaceShape',
	#superclass : 'OPPetriNetPlaceShape',
	#category : 'OpenPonk-PetriNets-DiagramElements',
	#package : 'OpenPonk-PetriNets',
	#tag : 'DiagramElements'
}

{ #category : 'private' }
OPPetriNetPTPlaceShape >> createTokenGroup [

	| label |
	super createTokenGroup.
	label := RSLabel new
		         color: self diagramTheme textColor;
		         text: '';
		         yourself.
	tokenGroup add: label.
	RSLocation new
		outer;
		left;
		offset: -2 @ 0;
		stick: label on: tokenGroup first.
	^ tokenGroup
]

{ #category : 'private' }
OPPetriNetPTPlaceShape >> tokenCircle [
	"returns circle element representing presence of token(s)"

	^ self tokenGroup first
]

{ #category : 'private' }
OPPetriNetPTPlaceShape >> tokenCircleColorForAmount: aNumber [

	aNumber isZero ifTrue: [ ^ Color transparent ].
	^ self isShowingModifiedSimulatedTokens
		  ifTrue: [ self diagramTheme simulationAccentColor ]
		  ifFalse: [ self diagramTheme inkColor ]
]

{ #category : 'private' }
OPPetriNetPTPlaceShape >> tokenLabel [
	"returns label element representing amount of tokens"

	^ self tokenGroup second
]

{ #category : 'private' }
OPPetriNetPTPlaceShape >> tokenLabelColor [

	^ self isShowingModifiedSimulatedTokens
		  ifTrue: [ self diagramTheme simulationAccentColor ]
		  ifFalse: [ self diagramTheme textColor ]
]

{ #category : 'accessing' }
OPPetriNetPTPlaceShape >> tokenText: aString [

	"sets token amount label text"

	self tokenLabel text: aString.
	self tokenCircle announce: (RSPositionChangedEvent new
			 oldPosition: self tokenCircle position;
			 newPosition: self tokenCircle position;
			 yourself)
]

{ #category : 'rendering' }
OPPetriNetPTPlaceShape >> updateDetailsFromTheme [

	self tokenCircle color: (self tokenCircleColorForAmount: self displayedTokens).
	self tokenLabel color: self tokenLabelColor.
	self tokenCircle signalUpdate.
	self tokenLabel signalUpdate
]

{ #category : 'private' }
OPPetriNetPTPlaceShape >> updateTokenAmount: aNumber [
	"updates token shape and label to show aNumber amount of tokens"

	self tokenCircle color: (self tokenCircleColorForAmount: aNumber).
	self tokenLabel color: self tokenLabelColor.
	self tokenText: (aNumber < 2
			 ifTrue: [ '' ]
			 ifFalse: [ aNumber asString ]).
	self tokenCircle signalUpdate.
	self tokenLabel signalUpdate.
	^ self tokenCircle
]
