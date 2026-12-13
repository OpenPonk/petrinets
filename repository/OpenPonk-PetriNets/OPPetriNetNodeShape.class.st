"
Abstract base class for diagram elements representing Petri Net nodes. Handles rendering logic, color properties via traits, and interactions for its underlying Roassal shape.
"
Class {
	#name : 'OPPetriNetNodeShape',
	#superclass : 'OPBoundNode',
	#traits : 'OPTColoredAsFill',
	#classTraits : 'OPTColoredAsFill classTrait',
	#category : 'OpenPonk-PetriNets-DiagramElements',
	#package : 'OpenPonk-PetriNets',
	#tag : 'DiagramElements'
}

{ #category : 'rendering' }
OPPetriNetNodeShape >> renderShapeDetails [

	| label |
	label := OPRSLabeled new.
	label location below.
	label color: self diagramTheme textColor.
	roassalShape addInteraction: label
]

{ #category : 'interactions' }
OPPetriNetNodeShape >> selectableInteraction [

	^ OPRSSelectable highlightBorderColorBlue
]

{ #category : 'rendering' }
OPPetriNetNodeShape >> updateBorderColorFromTheme [

	self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
			| key |
			key := selectable copyKey , 'border'.
			self roassalShape properties at: key ifPresent: [ :savedBorders |
					savedBorders do: [ :eachBorder | eachBorder color: self diagramTheme inkColor ].
					self roassalShape borderColor: self diagramTheme selectionColor.
					^ self ] ].
	self roassalShape borderColor: self diagramTheme inkColor
]

{ #category : 'rendering' }
OPPetriNetNodeShape >> updateDetailsFromTheme [

	self subclassResponsibility
]

{ #category : 'rendering' }
OPPetriNetNodeShape >> updateRenderFromModel [

	(roassalShape propertyAt: #RSLabeled) text: self modelElement name.

	super updateRenderFromModel.

	roassalShape signalUpdate
]

{ #category : 'rendering' }
OPPetriNetNodeShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	self updateBorderColorFromTheme.
	roassalShape propertyAt: #RSLabeled ifPresent: [ :labelShape |
			labelShape color: self diagramTheme textColor.
			labelShape signalUpdate ].
	self updateDetailsFromTheme.
	super updateRenderFromTheme.
	self roassalShape signalUpdate
]
