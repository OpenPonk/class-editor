"
Verifies icon caching, theme reset behavior, dimensions, and dark-theme visibility for UML class editor icons.
"
Class {
	#name : 'OPUmlIconsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ClassEditor-Tests-Plugin',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'Plugin'
}

{ #category : 'helpers' }
OPUmlIconsTest >> averageOpaqueLuminanceOf: aForm [

	| opaqueCount luminanceSum |
	opaqueCount := 0.
	luminanceSum := 0.0.
	0 to: aForm width - 1 do: [ :x |
			0 to: aForm height - 1 do: [ :y |
					| pixelColor |
					pixelColor := aForm colorAt: x @ y.
					pixelColor alpha > 0.1 ifTrue: [
							opaqueCount := opaqueCount + 1.
							luminanceSum := luminanceSum + pixelColor luminance ] ] ].
	^ opaqueCount > 0
		  ifTrue: [ luminanceSum / opaqueCount ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'tests' }
OPUmlIconsTest >> testAllIconsAreCachedPerThemeAndVisibleInDarkMode [

	| selectors |
	selectors := OPUmlIcons iconSelectors.
	self assert: selectors size equals: 15.
	self assertCollection: selectors includesAll: #( #interfaceIcon #interfaceRealizationIcon ).
	[
		OPDiagramTheme use: OPDiagramTheme light during: [
				OPUmlIcons resetIcons.
				selectors do: [ :eachSelector |
						| firstIcon secondIcon |
						firstIcon := OPUmlIcons perform: eachSelector.
						secondIcon := OPUmlIcons perform: eachSelector.
						self assert: firstIcon class equals: Form.
						self assert: firstIcon extent equals: 16 @ 16.
						self assert: firstIcon identicalTo: secondIcon ] ].
		OPDiagramTheme use: OPDiagramTheme dark during: [
				OPUmlIcons resetIcons.
				selectors do: [ :eachSelector |
						| firstIcon secondIcon averageLuminance |
						firstIcon := OPUmlIcons perform: eachSelector.
						secondIcon := OPUmlIcons perform: eachSelector.
						self assert: firstIcon identicalTo: secondIcon.
						averageLuminance := self averageOpaqueLuminanceOf: firstIcon.
						self assert: averageLuminance > 0.5 description: (String streamContents: [ :stream |
									 stream nextPutAll: 'UML icon '.
									 stream nextPutAll: eachSelector asString.
									 stream nextPutAll: ' must remain clearly visible in dark theme' ]) ] ] ] ensure: [ OPUmlIcons resetIcons ]
]

{ #category : 'tests' }
OPUmlIconsTest >> testAllIconsProvideHiDpiFormSetsAndScalingMappings [

	| selectors formMapping |
	selectors := OPUmlIcons iconSelectors.
	self assert: selectors size equals: 15.
	formMapping := ScalingCanvas classPool at: #FormMapping.
	[
		{
			(PharoLightTheme new -> false).
			(PharoDarkTheme new -> true) } do: [ :eachAssociation |
				OPIconThemeAdapter useUITheme: eachAssociation key during: [
						OPUmlIcons resetIcons.
						selectors do: [ :eachSelector |
								| form1x formSet form2x |
								form1x := OPUmlIcons perform: eachSelector.
								formSet := OPUmlIcons formSetAt: eachSelector ifAbsent: [ nil ].
								self assert: formSet class identicalTo: FormSet.
								self assert: form1x identicalTo: formSet asForm.
								self assert: form1x extent equals: 16 @ 16.
								self assertCollection: (formSet forms collect: #extent) hasSameElements: {
										(16 @ 16).
										(32 @ 32) }.
								form2x := formSet asFormAtScale: 2.
								self assert: (formMapping at: form1x ifAbsent: [ nil ]) identicalTo: form2x.
								eachAssociation value ifTrue: [
										self assert: (self averageOpaqueLuminanceOf: form1x) > 0.5 description: (String streamContents: [ :stream |
													 stream nextPutAll: '1x UML icon '.
													 stream nextPutAll: eachSelector asString.
													 stream nextPutAll: ' must remain readable in dark theme' ]).
										self assert: (self averageOpaqueLuminanceOf: form2x) > 0.5 description: (String streamContents: [ :stream |
													 stream nextPutAll: '2x UML icon '.
													 stream nextPutAll: eachSelector asString.
													 stream nextPutAll: ' must remain readable in dark theme' ]) ] ] ] ] ] ensure: [ OPUmlIcons resetIcons ]
]
