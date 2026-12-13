"
A DCPetriNetPlaceControllerTest is a test class for testing the behavior of DCPetriNetPlaceController
"
Class {
	#name : 'OPPetriNetPlaceWithTokensControllerTest',
	#superclass : 'OPPetriNetNodeControllerTest',
	#category : 'OpenPonk-PetriNets-Tests-Controllers',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPPetriNetPlaceWithTokensControllerTest class >> diagramElementClass [

	^ OPPetriNetPTPlaceShape
]

{ #category : 'constants' }
OPPetriNetPlaceWithTokensControllerTest >> controllerClass [
	^ OPPetriNetPTPlaceController
]

{ #category : 'constants' }
OPPetriNetPlaceWithTokensControllerTest >> modelClass [
	^ OPPetriNetPTPlace
]

{ #category : 'tests' }
OPPetriNetPlaceWithTokensControllerTest >> testTokenGroupFrom [

	| expectedInkColor expectedTextColor |
	controller createModelIn: diagramController model.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	expectedInkColor := controller diagramElement diagramTheme inkColor.
	expectedTextColor := controller diagramElement diagramTheme textColor.
	controller model tokens: 0.
	self assert: controller diagramElement tokenCircle color equals: Color transparent.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: ''.
	controller model tokens: 1.
	self assert: controller diagramElement tokenCircle color equals: expectedInkColor.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: ''.
	controller model tokens: 111.
	self assert: controller diagramElement tokenCircle color equals: expectedInkColor.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: '111'.
	controller model tokens: 9.
	self assert: controller diagramElement tokenCircle color equals: expectedInkColor.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: '9'.
	controller model tokens: 1.
	self assert: controller diagramElement tokenCircle color equals: expectedInkColor.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: ''.
	controller model tokens: 1.
	controller model tokens: 0.
	self assert: controller diagramElement tokenCircle color equals: Color transparent.
	self assert: controller diagramElement tokenLabel color equals: expectedTextColor.
	self assert: controller diagramElement tokenLabel text equals: ''
]
