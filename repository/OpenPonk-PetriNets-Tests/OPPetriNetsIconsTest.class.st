"
Verifies per-theme caching, OPIconProvider resolution, and dark-theme luminance adaptation for Petri Net GUI icons.
"
Class {
	#name : 'OPPetriNetsIconsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-PetriNets-Tests-Icons',
	#package : 'OpenPonk-PetriNets-Tests',
	#tag : 'Icons'
}

{ #category : 'helpers' }
OPPetriNetsIconsTest >> alphaValuesOf: aForm [

	| form32 width height values |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	width := form32 width.
	height := form32 height.
	values := ByteArray new: width * height.
	1 to: values size do: [ :index | values at: index put: ((form32 bits at: index) bitShift: -24) ].
	^ values
]

{ #category : 'helpers' }
OPPetriNetsIconsTest >> averageOpaqueLuminanceOf: aForm [

	| form32 bits opaqueCount luminanceSum |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	opaqueCount := 0.
	luminanceSum := 0.0.
	1 to: bits size do: [ :index |
			| pixel alpha |
			pixel := bits at: index.
			alpha := pixel bitShift: -24.
			alpha > 16 ifTrue: [
					| red green blue |
					red := ((pixel bitShift: -16) bitAnd: 255) / 255.0.
					green := ((pixel bitShift: -8) bitAnd: 255) / 255.0.
					blue := (pixel bitAnd: 255) / 255.0.
					opaqueCount := opaqueCount + 1.
					luminanceSum := luminanceSum + (Color r: red g: green b: blue) luminance ] ].
	opaqueCount = 0 ifTrue: [ ^ 0.0 ].
	^ luminanceSum / opaqueCount
]

{ #category : 'running' }
OPPetriNetsIconsTest >> tearDown [

	OPIcons resetIcons.
	super tearDown
]

{ #category : 'tests' }
OPPetriNetsIconsTest >> testAllIconsCachePerThemeAndAdaptInDarkThemes [

	| iconSelectors lightForms |
	iconSelectors := #( #arcIcon #inhibitorArcIcon #petriNetIcon #placeIcon #resetArcIcon #transitionIcon ).
	lightForms := Dictionary new.
	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			iconSelectors do: [ :selector |
					| firstForm secondForm |
					firstForm := OPPetriNetsIcons perform: selector.
					secondForm := OPPetriNetsIcons perform: selector.
					self assert: firstForm isForm description: (String streamContents: [ :stream |
								 stream nextPutAll: 'OPPetriNetsIcons>>#'.
								 stream nextPutAll: selector asString.
								 stream nextPutAll: ' must return a Form' ]).
					self assert: secondForm identicalTo: firstForm.
					lightForms at: selector put: firstForm ] ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					iconSelectors do: [ :selector |
							| lightForm darkForm cachedDarkForm lightAlphas darkAlphas |
							lightForm := lightForms at: selector.
							darkForm := OPPetriNetsIcons perform: selector.
							cachedDarkForm := OPPetriNetsIcons perform: selector.
							self assert: cachedDarkForm identicalTo: darkForm.
							self assert: darkForm extent equals: lightForm extent.
							lightAlphas := self alphaValuesOf: lightForm.
							darkAlphas := self alphaValuesOf: darkForm.
							1 to: lightAlphas size do: [ :index |
							(lightAlphas at: index) = 0 ifTrue: [ self assert: (darkAlphas at: index) equals: 0 ] ].
							self assert: (self averageOpaqueLuminanceOf: darkForm) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted OPPetriNetsIcons>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]) ] ] ]
]

{ #category : 'tests' }
OPPetriNetsIconsTest >> testInheritsFromOPIconsAndResolvesThroughIconProvider [

	| expectedSelectors provider |
	expectedSelectors := #( #arcIcon #inhibitorArcIcon #petriNetIcon #placeIcon #resetArcIcon #transitionIcon ).
	self assert: OPPetriNetsIcons superclass identicalTo: OPIcons.
	self assertCollection: OPPetriNetsIcons iconSelectors hasSameElements: expectedSelectors.
	provider := OPIconProvider new.
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| resolvedIcon |
			resolvedIcon := provider iconNamed: #petriNetIcon ifAbsent: [ nil ].
			self assert: resolvedIcon isForm description: 'OPIconProvider must resolve OPPetriNetsIcons selectors'.
			self assert: resolvedIcon identicalTo: OPPetriNetsIcons petriNetIcon ]
]
