"
Diagram element representing a Petri Net place.
Manages the rendering details of its underlying Roassal shape, including the dynamic rendering of inner token indicators.
"
Class {
	#name : 'OPPetriNetPlaceShape',
	#superclass : 'OPPetriNetNodeShape',
	#instVars : [
		'tokenGroup'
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

{ #category : 'private' }
OPPetriNetPlaceShape >> createTokenGroup [

	| circle |
	circle := RSCircle new
		          size: 12;
		          color: self diagramTheme inkColor;
		          yourself.
	^ tokenGroup := RSGroup with: circle
]

{ #category : 'removing' }
OPPetriNetPlaceShape >> removeRender [

	super removeRender.
	tokenGroup := nil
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

	self updateTokenAmount: self modelElement tokens.
	
	super updateRenderFromModel
]

{ #category : 'private' }
OPPetriNetPlaceShape >> updateTokenAmount: aValue [
	self subclassResponsibility
]
