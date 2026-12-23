"
Modal choice dialog presented when saving a Petri Net simulation state whose places exceed their configured capacities. Lists affected places and lets the user cancel, clamp tokens to capacity, or save over capacity.
"
Class {
	#name : 'OPPetriNetOverCapacitySaveDialog',
	#superclass : 'SpPresenter',
	#instVars : [
		'iconPresenter',
		'messagePresenter',
		'overCapacityPlaces',
		'selectedAction'
	],
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'instance creation' }
OPPetriNetOverCapacitySaveDialog class >> overCapacityPlaces: aCollection [

	^ self new
		  overCapacityPlaces: aCollection;
		  yourself
]

{ #category : 'layout' }
OPPetriNetOverCapacitySaveDialog >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		  spacing: 10;
		  add: iconPresenter expand: false;
		  add: messagePresenter expand: true;
		  yourself
]

{ #category : 'initialization' }
OPPetriNetOverCapacitySaveDialog >> initialize [

	super initialize.
	selectedAction := #cancel.
	overCapacityPlaces := #(  )
]

{ #category : 'initialization' }
OPPetriNetOverCapacitySaveDialog >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		title: 'Places Exceed Capacity';
		initialExtent: 460 @ 220;
		cancelAction: [
				selectedAction := #cancel.
				aDialogWindowPresenter
					beCancel;
					close ];
		addDefaultButton: 'Cancel' do: [ :dialog |
			selectedAction := #cancel.
			dialog
				beCancel;
				close ];
		addButton: 'Clamp to capacity' do: [ :dialog |
			selectedAction := #clamp.
			dialog
				beOk;
				close ];
		addButton: 'Save over capacity' do: [ :dialog |
			selectedAction := #saveOverCapacity.
			dialog
				beOk;
				close ]
]

{ #category : 'initialization' }
OPPetriNetOverCapacitySaveDialog >> initializePresenters [

	iconPresenter := self newImage
		                 image: (self iconNamed: #warning);
		                 yourself.
	messagePresenter := self newText
		                    beNotEditable;
		                    yourself
]

{ #category : 'accessing' }
OPPetriNetOverCapacitySaveDialog >> messageText [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'The following places exceed their configured capacity:'.
			  stream cr.
			  overCapacityPlaces do: [ :eachPlaceSimulator |
					  | placeName |
					  placeName := eachPlaceSimulator model name.
					  (placeName isNil or: [ placeName trimBoth isEmpty ]) ifTrue: [ placeName := 'Unnamed place' ].
					  stream cr.
					  stream nextPutAll: '- '.
					  stream nextPutAll: placeName.
					  stream nextPutAll: ' ('.
					  stream print: eachPlaceSimulator petriNetTokens.
					  stream nextPutAll: ' tokens, capacity '.
					  stream print: eachPlaceSimulator capacity.
					  stream nextPut: $) ].
			  stream cr.
			  stream cr.
			  stream nextPutAll: 'Choose how to save the current simulation state.' ]
]

{ #category : 'accessing' }
OPPetriNetOverCapacitySaveDialog >> overCapacityPlaces: aCollection [

	overCapacityPlaces := aCollection asArray.
	messagePresenter text: self messageText
]

{ #category : 'accessing' }
OPPetriNetOverCapacitySaveDialog >> selectedAction [

	^ selectedAction
]
