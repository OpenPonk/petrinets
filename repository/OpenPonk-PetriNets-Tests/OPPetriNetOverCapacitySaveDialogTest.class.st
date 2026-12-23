"
Headless tests for the over-capacity save confirmation dialog, verifying formatted place details and cancel, clamp, and save-over-capacity button outcomes.
"
Class {
	#name : 'OPPetriNetOverCapacitySaveDialogTest',
	#superclass : 'TestCase',
	#instVars : [
		'existingWindows'
	],
	#category : 'OpenPonk-PetriNets-Tests-Simulation',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'Simulation'
}

{ #category : 'running' }
OPPetriNetOverCapacitySaveDialogTest >> setUp [

	super setUp.
	existingWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet
]

{ #category : 'running' }
OPPetriNetOverCapacitySaveDialogTest >> tearDown [

	| currentWindows |
	existingWindows ifNotNil: [
			currentWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
			(currentWindows difference: existingWindows) do: #delete.
			existingWindows := nil ].
	super tearDown
]

{ #category : 'tests' }
OPPetriNetOverCapacitySaveDialogTest >> testMessageFormattingAndButtonSelections [

	| firstPlace secondPlace firstPlaceSimulator secondPlaceSimulator dialog dialogWindow buttonsByLabel |
	firstPlace := (OPPetriNetPTPlace named: 'P1')
		              capacity: 2;
		              tokens: 1;
		              yourself.
	secondPlace := (OPPetriNetPTPlace named: '')
		               capacity: 3;
		               tokens: 0;
		               yourself.
	firstPlaceSimulator := (OPPetriNetPlaceSimulator model: firstPlace)
		                       petriNetTokens: 5;
		                       yourself.
	secondPlaceSimulator := (OPPetriNetPlaceSimulator model: secondPlace)
		                        petriNetTokens: 4;
		                        yourself.

	dialog := OPPetriNetOverCapacitySaveDialog overCapacityPlaces: {
			          firstPlaceSimulator.
			          secondPlaceSimulator }.
	self assert: dialog selectedAction equals: #cancel.
	self
		assert: (dialog messageText includesSubstring: 'P1 (5 tokens, capacity 2)')
		description: 'Dialog message must list named over-capacity place details'.
	self
		assert: (dialog messageText includesSubstring: 'Unnamed place (4 tokens, capacity 3)')
		description: 'Dialog message must fall back to a readable label for unnamed places'.

	dialogWindow := dialog asDialogWindow.
	dialogWindow open.
	[
		self assert: dialogWindow isOpen description: 'Dialog window must build and open its layout cleanly'.
		self assert: dialogWindow title equals: 'Places Exceed Capacity'.
		buttonsByLabel := (dialogWindow buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
		self assert: (dialogWindow buttons collect: #label as: Array) equals: #( 'Cancel' 'Clamp to capacity' 'Save over capacity' ).
		self assert: dialogWindow defaultButton label equals: 'Cancel'.

		(buttonsByLabel at: 'Clamp to capacity') performAction.
		self assert: dialog selectedAction equals: #clamp.
		self deny: dialogWindow isOpen description: 'Choosing Clamp to capacity must close the dialog' ] ensure: [
		dialogWindow isOpen ifTrue: [ dialogWindow close ] ].

	dialog := OPPetriNetOverCapacitySaveDialog overCapacityPlaces: { firstPlaceSimulator }.
	dialogWindow := dialog asDialogWindow.
	buttonsByLabel := (dialogWindow buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
	(buttonsByLabel at: 'Save over capacity') performAction.
	self assert: dialog selectedAction equals: #saveOverCapacity.

	dialog := OPPetriNetOverCapacitySaveDialog overCapacityPlaces: { firstPlaceSimulator }.
	dialogWindow := dialog asDialogWindow.
	buttonsByLabel := (dialogWindow buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
	(buttonsByLabel at: 'Cancel') performAction.
	self assert: dialog selectedAction equals: #cancel.

	dialog := OPPetriNetOverCapacitySaveDialog overCapacityPlaces: { firstPlaceSimulator }.
	dialogWindow := dialog asDialogWindow.
	dialogWindow triggerCancelAction.
	self assert: dialog selectedAction equals: #cancel
]
