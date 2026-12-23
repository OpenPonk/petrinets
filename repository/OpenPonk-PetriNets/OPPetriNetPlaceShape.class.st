"
Diagram element representing a Petri Net place.
Manages the rendering details of its underlying Roassal shape, including the dynamic rendering of inner token indicators.
"
Class {
	#name : 'OPPetriNetPlaceShape',
	#superclass : 'OPPetriNetNodeShape',
	#instVars : [
		'tokenGroup',
		'simulatedTokens'
	],
	#category : 'OpenPonk-PetriNets-DiagramElements',
	#package : 'OpenPonk-PetriNets',
	#tag : 'DiagramElements'
}

{ #category : 'interactions' }
OPPetriNetPlaceShape >> addInteractions [

	super addInteractions.
	self addEventForwardingFrom: self tokenCircle to: self roassalShape
]

{ #category : 'accessing' }
OPPetriNetPlaceShape >> attachedShapes [

	^ super attachedShapes , { tokenGroup }
]

{ #category : 'actions' }
OPPetriNetPlaceShape >> clearSimulatedTokens [

	self simulatedTokens: nil
]

{ #category : 'private' }
OPPetriNetPlaceShape >> createTokenGroup [

	| circle |
	circle := RSCircle new
		          size: 12;
		          color: self diagramTheme inkColor;
		          yourself.
	^ tokenGroup := RSGroup with: circle
]

{ #category : 'accessing' }
OPPetriNetPlaceShape >> displayedTokens [

	^ simulatedTokens ifNil: [ self modelElement tokens ]
]

{ #category : 'testing' }
OPPetriNetPlaceShape >> isShowingModifiedSimulatedTokens [

	^ simulatedTokens isNotNil and: [ simulatedTokens ~= self modelElement tokens ]
]

{ #category : 'removing' }
OPPetriNetPlaceShape >> removeRender [

	super removeRender.
	tokenGroup := nil.
	simulatedTokens := nil
]

{ #category : 'rendering' }
OPPetriNetPlaceShape >> renderBasicShape [

	^ RSCircle new
		  size: 40;
		  borderColor: self diagramTheme inkColor;
		  yourself
]

{ #category : 'rendering' }
OPPetriNetPlaceShape >> renderShapeDetails [

	super renderShapeDetails.
	self canvas addAll: self createTokenGroup.
	RSLocation new stick: self tokenCircle on: self roassalShape
]

{ #category : 'accessing' }
OPPetriNetPlaceShape >> simulatedTokens [

	^ simulatedTokens
]

{ #category : 'accessing' }
OPPetriNetPlaceShape >> simulatedTokens: anIntegerOrNil [

	simulatedTokens := anIntegerOrNil.
	self isRendered ifTrue: [ self updateTokenAmount: self displayedTokens ]
]

{ #category : 'private' }
OPPetriNetPlaceShape >> tokenCircle [
	"returns circle element representing presence of token(s)"

	^ self subclassResponsibility
]

{ #category : 'private' }
OPPetriNetPlaceShape >> tokenGroup [

	^ tokenGroup
]

{ #category : 'rendering' }
OPPetriNetPlaceShape >> updateRenderFromModel [

	self updateTokenAmount: self displayedTokens.
	super updateRenderFromModel
]

{ #category : 'private' }
OPPetriNetPlaceShape >> updateTokenAmount: aValue [
	self subclassResponsibility
]
