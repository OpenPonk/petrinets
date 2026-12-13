"
Diagram element representing a standard directed arc in a Petri Net. Manages the rendering details, routing, and head markers of its underlying Roassal shape.
"
Class {
	#name : 'OPPetriNetArcShape',
	#superclass : 'OPEdge',
	#category : 'OpenPonk-PetriNets-DiagramElements',
	#package : 'OpenPonk-PetriNets',
	#tag : 'DiagramElements'
}

{ #category : 'initialization' }
OPPetriNetArcShape >> createOwnedElementsWithoutController [

	self ownedElements ifNotEmpty: [ ^ self ].
	OPPetriNetArcNameShape in: self
]

{ #category : 'hooks' }
OPPetriNetArcShape >> headMarker [
	"line decoration shape used as head marker"

	^ self subclassResponsibility
]

{ #category : 'rendering' }
OPPetriNetArcShape >> renderBasicShape [

	^ OPRSTheme use: self diagramTheme during: [
			  OPRSPolyline new
				  markerEnd: self headMarker;
				  withBorderAttachPoint;
				  controlPointsController: OPRSDraggableCPController new;
				  addInteraction: OPRSDraggableControlPoints;
				  color: self diagramTheme inkColor;
				  from: self source roassalShape;
				  to: self target roassalShape;
				  yourself ]
]

{ #category : 'rendering' }
OPPetriNetArcShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	self updateStrokeColorFromTheme.
	super updateRenderFromTheme.
	self roassalShape signalUpdate
]

{ #category : 'rendering' }
OPPetriNetArcShape >> updateStrokeColorFromTheme [

	OPRSTheme use: self diagramTheme during: [
			self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
					| key |
					key := selectable copyKey , 'color'.
					self roassalShape properties at: key ifPresent: [
							self roassalShape properties at: key put: (OrderedCollection with: self diagramTheme inkColor).
							self roassalShape color: self diagramTheme selectionColor.
							^ self ] ].
			self roassalShape color: self diagramTheme inkColor ]
]
