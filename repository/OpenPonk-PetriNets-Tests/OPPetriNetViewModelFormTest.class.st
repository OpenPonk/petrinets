"
Tests dynamic property form generation, field bindings, and validation for Petri Net view models.
"
Class {
	#name : 'OPPetriNetViewModelFormTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-PetriNets-Tests-ViewModels',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testNodeViewModelRegistersBindingForName [

	| form viewModel model |
	model := OPPetriNetPTPlace new name: 'P1'.
	viewModel := OPPetriNetNodeViewModel new model: model.
	form := OPPropertiesForm new.
	viewModel buildEditorForm: form.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name ).
	self assert: (form bindings collect: #class as: Array) equals: { OPFormTextBinding }.
	self
		assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array)
		equals: { SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testPlaceAndArcFormsIgnoreInvalidTypedNumberInput [

	| place placeViewModel placeForm tokensInput capacityInput arc arcViewModel arcForm weightInput |
	place := OPPetriNetPTPlace named: 'P1'.
	place
		tokens: 2;
		capacity: 5.
	placeViewModel := OPPetriNetPlaceViewModel new model: place.
	placeForm := OPPropertiesForm new.
	placeForm viewModel: placeViewModel.
	tokensInput := (placeForm bindings detect: [ :eachBinding | eachBinding selector = #tokens ]) presenter.
	capacityInput := (placeForm bindings detect: [ :eachBinding | eachBinding selector = #capacity ]) presenter.

	tokensInput text: '-1'.
	self assert: place tokens equals: 2.
	capacityInput text: '-5'.
	self assert: place capacity equals: 5.

	arc := OPPetriNetNormalArc from: place to: (OPPetriNetTransition named: 'T1').
	arc weight: 3.
	arcViewModel := OPPetriNetWeightedArcViewModel new model: arc.
	arcForm := OPPropertiesForm new.
	arcForm viewModel: arcViewModel.
	weightInput := (arcForm bindings detect: [ :eachBinding | eachBinding selector = #weight ]) presenter.

	#( '' '0' '-2' 'abc' ) do: [ :invalidText |
			weightInput text: invalidText.
			self assert: arc weight equals: 3 ]
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testPlaceViewModelBindsTokensAndCapacity [

	| form viewModel model |
	model := OPPetriNetPTPlace new
		         tokens: 5;
		         capacity: 20;
		         yourself.
	viewModel := OPPetriNetPlaceViewModel new model: model.
	form := OPPropertiesForm new.
	viewModel buildEditorForm: form.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity #capacity ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormNumberBinding.
			OPFormCheckboxBinding.
			OPFormNumberBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpNumberInputFieldPresenter.
			SpCheckBoxPresenter.
			SpNumberInputFieldPresenter }
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testPlaceViewModelHidesCapacityWhenUnlimitedAndTogglesWithUndoRedo [

	| form viewModel model undoManager limitedCheckbox capacityInput bindingsBeforeEdit |
	model := OPPetriNetPTPlace named: 'P1'.
	model tokens: 3.
	viewModel := OPPetriNetPlaceViewModel new model: model.
	undoManager := OPUndoManager new.
	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: viewModel.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity ).
	limitedCheckbox := (form bindings detect: [ :eachBinding | eachBinding selector = #hasLimitedCapacity ]) presenter.
	self deny: limitedCheckbox state description: 'Unlimited place must show unchecked Limited capacity checkbox'.

	limitedCheckbox state: true.
	self assert: model capacity equals: 3.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity #capacity ).
	capacityInput := (form bindings detect: [ :eachBinding | eachBinding selector = #capacity ]) presenter.
	self assert: capacityInput number equals: 3.

	bindingsBeforeEdit := form bindings copy.
	capacityInput text: '8'.
	self assert: model capacity equals: 8.
	self assert: form bindings asArray equals: bindingsBeforeEdit asArray.

	limitedCheckbox := (form bindings detect: [ :eachBinding | eachBinding selector = #hasLimitedCapacity ]) presenter.
	limitedCheckbox state: false.
	self assert: model capacity equals: SmallInteger maxVal.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity ).

	undoManager undo.
	self assert: model capacity equals: 8.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity #capacity ).
	self assert: (form bindings detect: [ :eachBinding | eachBinding selector = #capacity ]) presenter number equals: 8.

	bindingsBeforeEdit := form bindings copy.
	undoManager undo.
	self assert: model capacity equals: 3.
	self assert: form bindings asArray equals: bindingsBeforeEdit asArray.
	self assert: (form bindings detect: [ :eachBinding | eachBinding selector = #capacity ]) presenter number equals: 3.

	undoManager undo.
	self assert: model capacity equals: SmallInteger maxVal.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity ).

	undoManager redo.
	self assert: model capacity equals: 3.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #tokens #hasLimitedCapacity #capacity )
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testPlaceViewModelTokensOverCapacityEditAndUndoDoNotSignalWarning [

	| form viewModel model undoManager tokensInput signaled |
	model := OPPetriNetPTPlace named: 'P1'.
	model
		capacity: 5;
		tokens: 2.
	viewModel := OPPetriNetPlaceViewModel new model: model.
	undoManager := OPUndoManager new.
	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: viewModel.
	tokensInput := (form bindings detect: [ :eachBinding | eachBinding selector = #tokens ]) presenter.

	signaled := false.
	[
		tokensInput text: '10'.
		self assert: model tokens equals: 10.
		undoManager clear.
		tokensInput text: '1'.
		self assert: model tokens equals: 1.
		undoManager undo.
		self assert: model tokens equals: 10.
		undoManager redo.
		self assert: model tokens equals: 1 ]
		on: OPPetriNetPlaceOverCapacity
		do: [ :warning |
				signaled := true.
				warning resume ].
	self
		deny: signaled
		description: 'Properties form token edits and undo/redo must resume over-capacity warnings without popping a modal'
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testRelatedElementsAndNodeDependentElementsAreOrderedAndDeduplicated [

	| petriNet place transition arcIn1 arcIn2 arcOut1 arcOut2 arcOut3 placeViewModel expectedOrder |
	petriNet := OPPetriNet named: 'Net'.
	place := OPPetriNetPTPlace named: 'P1'.
	transition := OPPetriNetTransition named: 'T1'.
	arcIn1 := OPPetriNetNormalArc from: transition to: place.
	arcIn2 := OPPetriNetNormalArc from: transition to: place.
	arcOut1 := OPPetriNetNormalArc from: place to: transition.
	arcOut2 := OPPetriNetInhibitorArc from: place to: transition.
	arcOut3 := OPPetriNetResetArc from: place to: transition.
	petriNet
		add: place;
		add: transition;
		add: arcIn1;
		add: arcIn2;
		add: arcOut1;
		add: arcOut2;
		add: arcOut3.

	expectedOrder := {
		                 arcIn1.
		                 arcIn2.
		                 arcOut1.
		                 arcOut2.
		                 arcOut3 }.
	self assert: place relatedElements isSequenceable description: 'Petri net node relatedElements must be sequenceable'.
	self assert: place relatedElements asArray equals: expectedOrder.

	placeViewModel := OPPetriNetPlaceViewModel new model: place.
	self assert: placeViewModel dependentElements isSequenceable description: 'Petri net node dependentElements must be sequenceable'.
	self assert: placeViewModel dependentElements asArray equals: expectedOrder
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testViewModelMetadataIconsAndAbstractFlags [

	| project projectController petriNet place transition normalArc inhibitorArc resetArc petriNetViewModel normalArcViewModel inhibitorArcViewModel resetArcViewModel |
	petriNet := OPPetriNet named: 'Net'.
	place := OPPetriNetPTPlace named: 'P1'.
	transition := OPPetriNetTransition named: 'T1'.
	normalArc := OPPetriNetNormalArc from: place to: transition.
	inhibitorArc := OPPetriNetInhibitorArc from: place to: transition.
	resetArc := OPPetriNetResetArc from: place to: transition.
	petriNet
		add: place;
		add: transition;
		add: normalArc;
		add: inhibitorArc;
		add: resetArc.

	project := OPProject named: 'PetriNetViewModelTest'.
	project addModel: petriNet.
	projectController := OPProjectController forProject: project.
	petriNetViewModel := projectController viewModelRegistry viewModelFor: petriNet.
	self assertCollection: petriNetViewModel childrenModels hasSameElements: {
			place.
			transition }.
	self assertCollection: petriNetViewModel allChildrenModels hasSameElements: {
			place.
			transition.
			normalArc.
			inhibitorArc.
			resetArc }.

	self assert: OPPetriNetNodeViewModel isAbstract description: 'Base node view model must be abstract'.
	self deny: OPPetriNetPlaceViewModel isAbstract description: 'Place view model must be concrete'.
	self assert: OPPetriNetArcViewModel isAbstract description: 'Base arc view model must be abstract'.
	self assert: OPPetriNetWeightedArcViewModel isAbstract description: 'Base weighted arc view model must be abstract'.
	self deny: OPPetriNetNormalArcViewModel isAbstract description: 'Normal arc view model must be concrete'.
	self deny: OPPetriNetInhibitorArcViewModel isAbstract description: 'Inhibitor arc view model must be concrete'.
	self deny: OPPetriNetResetArcViewModel isAbstract description: 'Reset arc view model must be concrete'.

	normalArcViewModel := OPPetriNetNormalArcViewModel new model: normalArc.
	inhibitorArcViewModel := OPPetriNetInhibitorArcViewModel new model: inhibitorArc.
	resetArcViewModel := OPPetriNetResetArcViewModel new model: resetArc.

	self assert: normalArcViewModel icon class identicalTo: Form.
	self assert: inhibitorArcViewModel icon class identicalTo: Form.
	self assert: resetArcViewModel icon class identicalTo: Form.
	self assert: normalArcViewModel modelType equals: (OPModelObjectType named: 'Weighted Arc').
	self assert: normalArcViewModel nameOfType equals: 'Arc'.
	self assert: OPPetriNetsPlugin repositoryName equals: #petrinets
]

{ #category : 'tests' }
OPPetriNetViewModelFormTest >> testWeightedArcViewModelBindsWeight [

	| form viewModel model |
	model := OPPetriNetWeightedArc new
		         weight: 3;
		         yourself.
	viewModel := OPPetriNetWeightedArcViewModel new model: model.
	form := OPPropertiesForm new.
	viewModel buildEditorForm: form.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #weight ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormNumberBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpNumberInputFieldPresenter }
]
