"
Diagram element representing a Petri Net place.
Manages the rendering details of its underlying Roassal shape, including the dynamic rendering of inner token indicators.
"
Class {
	#name : 'OPPetriNetPlaceShape',
	#superclass : 'OPPetriNetNodeShape',
	#instVars : [
		'tokenGroup',
		'simulatedTokens',
		'simulatedTokensSuspendDepth'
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

	self isSimulatedTokensSuspended ifTrue: [ ^ self modelElement tokens ].
	^ simulatedTokens ifNil: [ self modelElement tokens ]
]

{ #category : 'testing' }
OPPetriNetPlaceShape >> isShowingModifiedSimulatedTokens [

	self isSimulatedTokensSuspended ifTrue: [ ^ false ].
	^ simulatedTokens isNotNil and: [ simulatedTokens ~= self modelElement tokens ]
]

{ #category : 'testing' }
OPPetriNetPlaceShape >> isSimulatedTokensSuspended [

	^ (simulatedTokensSuspendDepth ifNil: [ 0 ]) > 0
]

{ #category : 'removing' }
OPPetriNetPlaceShape >> removeRender [

	super removeRender.
	tokenGroup := nil.
	simulatedTokens := nil.
	simulatedTokensSuspendDepth := 0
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

{ #category : 'actions' }
OPPetriNetPlaceShape >> resumeSimulatedTokens [

	simulatedTokensSuspendDepth := (simulatedTokensSuspendDepth ifNil: [ 0 ]) - 1 max: 0.
	(simulatedTokensSuspendDepth = 0 and: [ self isRendered ]) ifTrue: [ self updateTokenAmount: self displayedTokens ]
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

{ #category : 'actions' }
OPPetriNetPlaceShape >> suspendSimulatedTokens [

	simulatedTokensSuspendDepth := (simulatedTokensSuspendDepth ifNil: [ 0 ]) + 1.
	(simulatedTokensSuspendDepth = 1 and: [ self isRendered ]) ifTrue: [ self updateTokenAmount: self displayedTokens ]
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
