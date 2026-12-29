"
A DCPetriNetTransitionSimulatorTest is a test class for testing the behavior of DCPetriNetTransitionSimulator
"
Class {
	#name : 'OPPetriNetTransitionSimulatorTest',
	#superclass : 'OPPetriNetNodeSimulatorTest',
	#instVars : [
		'inc',
		'out'
	],
	#category : 'OpenPonk-PetriNets-Tests-Simulation',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'Simulation'
}

{ #category : 'hooks' }
OPPetriNetTransitionSimulatorTest >> exampleModel [
	^ OPPetriNetTransition new
		name: 'T1';
		yourself
]

{ #category : 'running' }
OPPetriNetTransitionSimulatorTest >> setUp [

	super setUp.

	inc := OPPetriNetPlaceSimulator model: (OPPetriNetPTPlace new
			        tokens: 4;
			        yourself).
	(OPPetriNetNormalArcSimulator model: OPPetriNetNormalArc new)
		source: inc;
		target: simulator.

	out := OPPetriNetPlaceSimulator model: (OPPetriNetPTPlace new
			        tokens: 4;
			        yourself).
	(OPPetriNetNormalArcSimulator model: OPPetriNetNormalArc new)
		target: out;
		source: simulator
]

{ #category : 'hooks' }
OPPetriNetTransitionSimulatorTest >> simulatorClass [
	^ OPPetriNetTransitionSimulator
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testFireAndDisabledOrNonFiringGuards [

	simulator fire.
	self assert: inc petriNetTokens equals: 3.
	self assert: out petriNetTokens equals: 5.

	simulator fireOutgoing.
	self assert: out petriNetTokens equals: 5.

	inc petriNetTokens: 0.
	self deny: simulator isEnabled description: 'Transition with empty input place must not be enabled'.
	simulator fireIncoming.
	self assert: inc petriNetTokens equals: 0.
	simulator fireOutgoing.
	self assert: out petriNetTokens equals: 5
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testFiring [

	self assert: inc petriNetTokens equals: 4.
	self assert: out petriNetTokens equals: 4.
	simulator fireIncoming.
	self assert: inc petriNetTokens equals: 3.
	self assert: out petriNetTokens equals: 4.
	simulator fireOutgoing.
	self assert: inc petriNetTokens equals: 3.
	self assert: out petriNetTokens equals: 5.
	simulator doAction: 1.
	self assert: inc petriNetTokens equals: 2.
	self assert: out petriNetTokens equals: 5.
	simulator doAction: 2.
	self assert: inc petriNetTokens equals: 2.
	self assert: out petriNetTokens equals: 6.
	simulator step.
	self assert: inc petriNetTokens equals: 1.
	self assert: out petriNetTokens equals: 7
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testParallelIncomingNormalArcsAggregateRequiredTokens [

	| secondIncomingArc |
	secondIncomingArc := OPPetriNetNormalArc new
		                     weight: 1;
		                     yourself.
	(OPPetriNetNormalArcSimulator model: secondIncomingArc)
		source: inc;
		target: simulator.

	inc petriNetTokens: 1.
	self
		deny: simulator isEnabled
		description: 'Transition with two weight-1 incoming arcs from one place must not be enabled with only 1 token'.

	inc petriNetTokens: 2.
	self
		assert: simulator isEnabled
		description: 'Transition with two weight-1 incoming arcs from one place must be enabled with 2 tokens'.
	simulator fire.
	self assert: inc petriNetTokens equals: 0.
	self assert: out petriNetTokens equals: 5.

	secondIncomingArc weight: 3.
	inc petriNetTokens: 3.
	self
		deny: simulator isEnabled
		description: 'Transition requiring combined incoming weight 4 from one place must not be enabled with 3 tokens'.
	inc petriNetTokens: 4.
	self
		assert: simulator isEnabled
		description: 'Transition requiring combined incoming weight 4 from one place must be enabled with 4 tokens'.
	simulator fire.
	self assert: inc petriNetTokens equals: 0.
	self assert: out petriNetTokens equals: 6
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testParallelOutgoingNormalArcsAggregateTargetCapacity [

	| secondOutgoingArc |
	secondOutgoingArc := OPPetriNetNormalArc new
		                     weight: 1;
		                     yourself.
	(OPPetriNetNormalArcSimulator model: secondOutgoingArc)
		source: simulator;
		target: out.

	out model capacity: 5.
	out petriNetTokens: 5.
	self deny: simulator isEnabled description: 'Transition must not be enabled when target place is already at full capacity'.

	out petriNetTokens: 4.
	self
		deny: simulator isEnabled
		description: 'Transition with two weight-1 outgoing arcs to one place must not be enabled when only 1 capacity slot remains'.

	out petriNetTokens: 3.
	self
		assert: simulator isEnabled
		description: 'Transition with two weight-1 outgoing arcs to one place must be enabled when 2 capacity slots remain'.
	simulator fire.
	self assert: out petriNetTokens equals: 5
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testResetAndNormalIncomingArcsFireDeterministicallyRegardlessOfOrder [

	| transitionSimulator sourcePlaceSimulator normalArcSimulator resetArcSimulator |
	transitionSimulator := OPPetriNetTransitionSimulator model: (OPPetriNetTransition named: 'T2').
	sourcePlaceSimulator := OPPetriNetPlaceSimulator model: (OPPetriNetPTPlace new
			                         tokens: 1;
			                         yourself).
	resetArcSimulator := (OPPetriNetResetArcSimulator model: OPPetriNetResetArc new)
		                     source: sourcePlaceSimulator;
		                     target: transitionSimulator;
		                     yourself.
	normalArcSimulator := (OPPetriNetNormalArcSimulator model: OPPetriNetNormalArc new)
		                      source: sourcePlaceSimulator;
		                      target: transitionSimulator;
		                      yourself.

	self assert: (transitionSimulator instVarNamed: #incoming) first identicalTo: resetArcSimulator.
	self
		assert: transitionSimulator isEnabled
		description: 'Transition with Reset and Normal arc must be enabled when place satisfies Normal arc weight'.
	transitionSimulator fire.
	self assert: sourcePlaceSimulator petriNetTokens equals: 0.

	sourcePlaceSimulator petriNetTokens: 3.
	transitionSimulator fire.
	self assert: sourcePlaceSimulator petriNetTokens equals: 0.

	self
		deny: transitionSimulator isEnabled
		description: 'Transition with Reset and Normal arc must not be enabled when place has insufficient tokens for Normal arc'
]

{ #category : 'tests' }
OPPetriNetTransitionSimulatorTest >> testSteppable [

	self assert: simulator isSimulable description: 'Transition simulator must be simulable'.
	self assert: simulator isSteppable description: 'Transition simulator with sufficient incoming tokens must be steppable'.
	self assert: simulator isEnabled description: 'Transition simulator with sufficient incoming tokens must be enabled'
]
