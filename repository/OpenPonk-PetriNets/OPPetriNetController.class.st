"
Controller for the top-level Petri Net diagram. Manages the diagram lifecycle, initializes the palette, and handles diagram interactions.
"
Class {
	#name : 'OPPetriNetController',
	#superclass : 'OPDiagramController',
	#category : 'OpenPonk-PetriNets-Controllers',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Controllers'
}

{ #category : 'accessing' }
OPPetriNetController class >> viewModelClass [

	^ OPPetriNetViewModel
]

{ #category : 'connecting' }
OPPetriNetController >> canBeTargetFor: aController [
	^ (super canBeTargetFor: aController)
		or: [ aController isKindOf: OPPetriNetNodeController ]
]

{ #category : 'accessing' }
OPPetriNetController >> controllerFactory [
	^ super controllerFactory
		register: OPPetriNetInhibitorArcController
			forModel: OPPetriNetInhibitorArc;
		register: OPPetriNetResetArcController forModel: OPPetriNetResetArc;
		register: OPPetriNetNormalArcController
			forModel: OPPetriNetNormalArc;
		register: OPPetriNetTransitionController
			forModel: OPPetriNetTransition;
		register: OPPetriNetPTPlaceController forModel: OPPetriNetPTPlace
]

{ #category : 'ui interaction' }
OPPetriNetController >> initializePalette: aPalette [
	aPalette
		newCreationTool: 'Place' factory: [ OPPetriNetPTPlaceController new ] icon: OPPetriNetsIcons placeIcon;
		newCreationTool: 'Transition'
			factory: [ OPPetriNetTransitionController new ]
			icon: OPPetriNetsIcons transitionIcon;
		newSeparator;
		newConnectionCreationTool: 'Arc'
			factory: [ OPPetriNetNormalArcController new ]
			icon: OPPetriNetsIcons arcIcon;
		newConnectionCreationTool: 'Inhibitor Arc'
			factory: [ OPPetriNetInhibitorArcController new ]
			icon: OPPetriNetsIcons inhibitorArcIcon;
		newConnectionCreationTool: 'Reset Arc'
			factory: [ OPPetriNetResetArcController new ]
			icon: OPPetriNetsIcons resetArcIcon
]

{ #category : 'highlighting' }
OPPetriNetController >> withoutHighlightsDo: aBlock [

	| placeShapes |
	placeShapes := self controllers
		               select: [ :eachController | eachController diagramElement isKindOf: OPPetriNetPlaceShape ]
		               thenCollect: #diagramElement.
	placeShapes do: [ :eachShape | eachShape suspendSimulatedTokens ].
	^ [ super withoutHighlightsDo: aBlock ] ensure: [ placeShapes do: [ :eachShape | eachShape resumeSimulatedTokens ] ]
]
