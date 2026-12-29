"
View model for Petri Net places.
Provides form building specifications and icons to the workbench without GUI dependencies.
"
Class {
	#name : 'OPPetriNetPlaceViewModel',
	#superclass : 'OPPetriNetNodeViewModel',
	#category : 'OpenPonk-PetriNets-ViewModels',
	#package : 'OpenPonk-PetriNets',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPPetriNetPlaceViewModel class >> modelClass [ ^ OPPetriNetPTPlace
]

{ #category : 'building' }
OPPetriNetPlaceViewModel >> buildEditorForm: aForm [

	super buildEditorForm: aForm.
	(aForm bindNumberInput: 'Tokens' property: #tokens) minimum: 0.
	aForm bindCheckbox: 'Limited capacity' property: #hasLimitedCapacity.
	self model hasLimitedCapacity ifFalse: [ ^ self ].
	(aForm bindNumberInput: 'Capacity' property: #capacity) minimum: 0
]

{ #category : 'undo/redo' }
OPPetriNetPlaceViewModel >> commandForProperty: aSymbol accessor: anAccessor oldValue: anOldValue newValue: aNewValue [

	aSymbol = #tokens ifTrue: [
			^ OPPetriNetPlaceTokensChangeCommand
				  viewModel: self
				  selector: aSymbol
				  accessor: anAccessor
				  oldValue: anOldValue
				  newValue: aNewValue ].
	aSymbol = #hasLimitedCapacity ifTrue: [
			| newCapacity |
			newCapacity := aNewValue
				               ifTrue: [ self model tokens max: 1 ]
				               ifFalse: [ SmallInteger maxVal ].
			^ OPPropertyChangeCommand
				  viewModel: self
				  selector: #capacity
				  oldValue: self model capacity
				  newValue: newCapacity ].
	^ super
		  commandForProperty: aSymbol
		  accessor: anAccessor
		  oldValue: anOldValue
		  newValue: aNewValue
]

{ #category : 'accessing' }
OPPetriNetPlaceViewModel >> icon [ ^ OPPetriNetsIcons placeIcon
]

{ #category : 'accessing' }
OPPetriNetPlaceViewModel >> propertyNamed: aSymbol put: aValue [

	| wasLimited |
	aSymbol = #capacity ifFalse: [ ^ super propertyNamed: aSymbol put: aValue ].
	wasLimited := self model hasLimitedCapacity.
	self model capacity: aValue.
	wasLimited = self model hasLimitedCapacity
		ifTrue: [ self modelChanged ]
		ifFalse: [ self announcer announce: OPElementFormNeedsRebuild new ]
]
