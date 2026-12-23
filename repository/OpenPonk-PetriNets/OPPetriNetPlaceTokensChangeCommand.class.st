"
Undoable property change command for saving Petri Net place token counts from a simulation run. Resumes over-capacity warnings during execution, undo, and redo so authorized saves and history navigation never stall on interactive warnings.
"
Class {
	#name : 'OPPetriNetPlaceTokensChangeCommand',
	#superclass : 'OPPropertyChangeCommand',
	#category : 'OpenPonk-PetriNets-Simulation',
	#package : 'OpenPonk-PetriNets',
	#tag : 'Simulation'
}

{ #category : 'executing' }
OPPetriNetPlaceTokensChangeCommand >> applyValue: aValue [

	[ super applyValue: aValue ]
		on: OPPetriNetPlaceOverCapacity
		do: [ :warning | warning resume ]
]
