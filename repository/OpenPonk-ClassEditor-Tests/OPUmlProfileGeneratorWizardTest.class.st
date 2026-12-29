"
Unit tests verifying the Spec 2 UML profile generator wizard inputs, validation, window setup, and generated changes.
"
Class {
	#name : 'OPUmlProfileGeneratorWizardTest',
	#superclass : 'OPAbstractUITest',
	#instVars : [
		'preexistingWindows'
	],
	#category : 'OpenPonk-ClassEditor-Tests-UI',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'UI'
}

{ #category : 'running' }
OPUmlProfileGeneratorWizardTest >> setUp [

	super setUp.
	preexistingWindows := (self currentWorld submorphs select: [ :each | each isSystemWindow ]) asIdentitySet
]

{ #category : 'running' }
OPUmlProfileGeneratorWizardTest >> tearDown [

	| existing |
	existing := preexistingWindows ifNil: [ IdentitySet new ].
	self currentWorld submorphs copy do: [ :each |
		(each isSystemWindow and: [ (existing includes: each) not ]) ifTrue: [ each delete ] ].
	super tearDown
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testDefaultInputsForFreshProfile [

	| profile wizard |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self assert: wizard prefixInput text equals: 'Sample'.
	self assert: wizard packageInput text equals: 'Sample-Profile'.
	self
		assert: wizard generateButton isEnabled
		description: 'Generate button must be enabled when both prefix and package are non-empty'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testDefaultInputsPreserveConfiguredProfileMetadata [

	| profile wizard |
	profile := OPUMLProfile new
		           name: 'Sample';
		           implementationPrefix: 'Smp';
		           implementationPackage: 'Custom-Sample-Profile';
		           URI: 'https://example.org/custom-sample/1.0';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self assert: wizard prefixInput text equals: 'Smp'.
	self assert: wizard packageInput text equals: 'Custom-Sample-Profile'.
	self assert: wizard uriInput text equals: 'https://example.org/custom-sample/1.0'.
	self assertEmpty: wizard validationLabel label
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testDefaultInputsSanitizeSpacesAndSuggestUriForFreshProfile [

	| profile wizard digitsOnlyProfile leadingDigitProfile |
	profile := OPUMLProfile new
		           name: 'Security Profile';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self assert: wizard prefixInput text equals: 'SecurityProfile'.
	self assert: wizard packageInput text equals: 'Security-Profile-Profile'.
	self assert: wizard uriInput text equals: 'https://openponk.org/profiles/SecurityProfile'.
	self
		assert: wizard generateButton isEnabled
		description: 'Generate button must be enabled when sanitized prefix, package, and suggested URI are valid'.
	self
		assert: (wizard validationLabel label includesSubstring: 'no URI')
		description: 'Wizard must visibly notify the user when assigning a default URI to a profile without one'.

	leadingDigitProfile := OPUMLProfile new
		                       name: '2fa profile';
		                       yourself.
	wizard := OPUmlProfileGeneratorWizard on: leadingDigitProfile.
	self assert: wizard prefixInput text equals: 'FaProfile'.

	digitsOnlyProfile := OPUMLProfile new
		                     name: '123';
		                     yourself.
	wizard := OPUmlProfileGeneratorWizard on: digitsOnlyProfile.
	self assertEmpty: wizard prefixInput text.
	self
		deny: wizard generateButton isEnabled
		description: 'Generate button must be disabled when profile name yields no valid class prefix'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testDefaultPackageNameIsEmptyForBlankProfileName [

	| profile wizard |
	profile := OPUMLProfile new
		           name: '';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.

	self assertEmpty: wizard packageInput text.
	self deny: wizard generateButton isEnabled description: 'Generate button must be disabled when profile name is blank'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateButtonClickOpensChangesBrowserAndClosesWizardWindow [

	| profile stereotypePair wizard wizardWindow |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	stereotypePair := OPUmlCustomProfile new newStereotype: 'MyTag' to: (OPUMLXMISpecsStorage metaClassNamed: 'Class').
	profile packagedElements addAll: stereotypePair.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: 'Smp'.
	wizard packageInput text: 'Sample-Generated'.
	wizardWindow := wizard open.
	[
		wizard generateButton click.
		self deny: wizardWindow isOpen description: 'Clicking Generate button must close the wizard window'.
		self
			assert: ((self currentWorld submorphs reject: [ :each | preexistingWindows includes: each ]) anySatisfy: [ :each |
					 each isSystemWindow and: [ each model presenter class == CBChangesBrowser ] ])
			description: 'Clicking Generate button must open a CBChangesBrowser window' ] ensure: [
		wizardWindow isOpen ifTrue: [ wizardWindow close ] ]
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateButtonDisabledWhenPrefixOrPackageEmpty [

	| profile wizard |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: ''.
	self deny: wizard generateButton isEnabled description: 'Generate button must be disabled when class prefix is empty'.
	wizard prefixInput text: 'Smp'.
	wizard packageInput text: ''.
	self deny: wizard generateButton isEnabled description: 'Generate button must be disabled when target package is empty'.
	wizard packageInput text: 'Sample-Profile'.
	self assert: wizard generateButton isEnabled description: 'Generate button must be enabled once both inputs are non-empty'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateChangesRejectsEmptyPrefixOrPackage [

	| profile wizard |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: ''.
	self should: [ wizard generateChanges ] raise: AssertionFailure description: 'generateChanges must reject an empty class prefix'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateChangesRejectsInvalidPrefixAndSetsProfileUriOnSecurityProfile [

	| profile wizard changes extensionChanges |
	profile := OPUmlExamples exampleSecurityProfile.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: 'bad prefix'.
	self
		should: [ wizard generateChanges ]
		raise: AssertionFailure
		description: 'generateChanges must reject an invalid class prefix'.

	wizard prefixInput text: 'Sec'.
	wizard packageInput text: 'Security-Generated'.
	wizard uriInput text: 'https://example.org/security/1.0'.
	changes := wizard generateChanges.
	self assert: profile URI equals: 'https://example.org/security/1.0'.
	extensionChanges := changes select: [ :each | each changeClassName = #OPUMLComponent and: [ each isKindOf: ReAddMethodChange ] ].
	self assertCollection: (extensionChanges collect: #selector) hasSameElements: #( #extension_Secured #extension_Secured: )
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateChangesUpdatesProfileMetadataAndGeneratesPackageAndExtensions [

	| profile stereotypePair wizard changes extensionChanges classChange |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	stereotypePair := OPUmlCustomProfile new newStereotype: 'MyTag' to: (OPUMLXMISpecsStorage metaClassNamed: 'Class').
	profile packagedElements addAll: stereotypePair.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: 'Smp'.
	wizard packageInput text: 'Sample-Generated'.
	changes := wizard generateChanges.
	self assert: profile implementationPrefix equals: 'Smp'.
	self assert: profile implementationPackage equals: 'Sample-Generated'.
	self denyEmpty: changes.
	extensionChanges := changes select: [ :each | each changeClassName = #OPUMLClass and: [ each isKindOf: ReAddMethodChange ] ].
	self assertCollection: (extensionChanges collect: #selector) hasSameElements: #( #extension_MyTag #extension_MyTag: ).
	extensionChanges do: [ :each | self assert: each protocol equals: #'*Sample-Generated' ].
	classChange := changes detect: [ :each | each changeClassName = #SmpMyTag and: [ each isKindOf: ReAddClassChange ] ].
	self assert: classChange package equals: #'Sample-Generated'.
	self assert: classChange tag equals: #Model
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testGenerateOpensChangesBrowserAndClosesWizardWindow [

	| profile stereotypePair wizard wizardWindow changesBrowser |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	stereotypePair := OPUmlCustomProfile new newStereotype: 'MyTag' to: (OPUMLXMISpecsStorage metaClassNamed: 'Class').
	profile packagedElements addAll: stereotypePair.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	wizard prefixInput text: 'Smp'.
	wizard packageInput text: 'Sample-Generated'.
	wizardWindow := wizard open.
	[
		changesBrowser := wizard generate.
		[
			self assert: changesBrowser class identicalTo: CBChangesBrowser.
			self assert: changesBrowser window class identicalTo: SpDialogWindowPresenter.
			self assert: changesBrowser window isOpen description: 'Changes browser dialog must be open'.
			self deny: wizardWindow isOpen description: 'Wizard window must close after opening CBChangesBrowser' ] ensure: [
			changesBrowser ifNotNil: [ changesBrowser withWindowDo: [ :window | window close ] ] ] ] ensure: [
		wizardWindow isOpen ifTrue: [ wizardWindow close ] ]
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testProfileSetterAndUnnamedProfileDefaults [

	| wizard unnamedProfile |
	unnamedProfile := OPUMLProfile new.
	wizard := OPUmlProfileGeneratorWizard new.
	wizard profile: unnamedProfile.
	self assert: wizard profile identicalTo: unnamedProfile.
	self assertEmpty: wizard prefixInput text.
	self assertEmpty: wizard packageInput text.
	self assertEmpty: wizard uriInput text.
	self
		deny: wizard generateButton isEnabled
		description: 'Generate button must be disabled for an unnamed profile without prefix, package, or URI'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Class prefix is required')
		description: 'Validation label must explain missing class prefix for unnamed profile'
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testValidationDisablesGenerateForBlankProfileNameAndInvalidElementNames [

	| blankProfile blankWizard profile stereotype baseAttribute customAttribute enumeration literal wizard |
	self assert: OPUmlProfileGeneratorWizard new invalidProfileElementMessage identicalTo: nil.
	blankProfile := OPUMLProfile new
		                name: '   ';
		                URI: 'https://example.org/blank/1.0';
		                yourself.
	blankWizard := OPUmlProfileGeneratorWizard on: blankProfile.
	blankWizard prefixInput text: 'Blank'.
	blankWizard packageInput text: 'Blank-Profile'.
	self
		deny: blankWizard generateButton isEnabled
		description: 'Generate button must be disabled when profile name is blank even with manual inputs'.
	self
		assert: (blankWizard validationLabel label includesSubstring: 'Profile name is required')
		description: 'Validation label must explain that profile name is required'.
	self
		should: [ blankWizard generateChanges ]
		raise: AssertionFailure
		description: 'generateChanges must reject a blank profile name'.

	profile := OPUMLProfile new
		           name: 'Security Profile';
		           URI: 'https://example.org/security/1.0';
		           yourself.
	stereotype := OPUMLStereotype new name: 'Access Control'.
	baseAttribute := OPUMLProperty new name: 'base_Class'.
	customAttribute := OPUMLProperty new name: 'my prop'.
	stereotype ownedAttributes
		add: baseAttribute;
		add: customAttribute.
	enumeration := OPUMLEnumeration new name: 'Security Level'.
	literal := OPUMLEnumerationLiteral new name: 'High Priority'.
	enumeration ownedLiterals add: literal.
	profile packagedElements
		add: stereotype;
		add: enumeration.

	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Spaced stereotype name must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Stereotype ''Access Control''')
		description: 'Validation label must identify the invalid stereotype name'.
	self
		should: [ wizard generateChanges ]
		raise: AssertionFailure
		description: 'generateChanges must reject invalid stereotype name'.

	stereotype name: ''.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Empty stereotype name must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Stereotype name is required')
		description: 'Validation label must explain missing stereotype name'.

	stereotype name: '123Tag'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Digit-leading stereotype name must disable Generate'.

	stereotype name: 'Access-Control'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Hyphenated stereotype name must disable Generate'.

	stereotype name: 'Access_Control'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Spaced stereotype attribute name must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Stereotype attribute ''my prop''')
		description: 'Validation label must identify the invalid stereotype attribute name'.

	customAttribute name: 'my_prop'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Spaced enumeration name must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Enumeration ''Security Level''')
		description: 'Validation label must identify the invalid enumeration name'.

	enumeration name: 'Security_Level'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self deny: wizard generateButton isEnabled description: 'Spaced enumeration literal name must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Enumeration literal ''High Priority''')
		description: 'Validation label must identify the invalid enumeration literal name'.

	literal name: 'High_Priority'.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self assert: wizard generateButton isEnabled description: 'Valid identifier names with underscores must enable Generate'.
	self assertEmpty: wizard validationLabel label
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testValidationDisablesGenerateForInvalidPrefixPackageAndUri [

	| profile wizard |
	profile := OPUMLProfile new
		           name: 'Sample';
		           URI: 'https://example.org/sample/1.0';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	self assert: wizard generateButton isEnabled description: 'Configured profile with valid URI must enable Generate'.
	self assertEmpty: wizard validationLabel label.

	wizard prefixInput text: 'sample'.
	self deny: wizard generateButton isEnabled description: 'Lowercase class prefix must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'uppercase ASCII letter')
		description: 'Validation label must explain class prefix rules for lowercase input'.

	wizard prefixInput text: 'Sample Prefix'.
	self deny: wizard generateButton isEnabled description: 'Class prefix with spaces must disable Generate'.

	wizard prefixInput text: 'Sample'.
	wizard packageInput text: 'Sample Package'.
	self deny: wizard generateButton isEnabled description: 'Target package containing whitespace must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'whitespace')
		description: 'Validation label must explain package whitespace restriction'.

	wizard packageInput text: 'Sample-Profile'.
	wizard uriInput text: ''.
	self deny: wizard generateButton isEnabled description: 'Empty profile URI must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'Profile URI is required')
		description: 'Validation label must explain that Profile URI is required'.

	wizard uriInput text: 'https://example.org/my profile'.
	self deny: wizard generateButton isEnabled description: 'Profile URI containing whitespace must disable Generate'.
	self
		assert: (wizard validationLabel label includesSubstring: 'whitespace')
		description: 'Validation label must explain Profile URI whitespace restriction'.

	wizard uriInput text: 'https://example.org/sample/2.0'.
	self assert: wizard generateButton isEnabled description: 'Valid prefix, package, and URI must re-enable Generate'.
	self assertEmpty: wizard validationLabel label
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testWindowOpensWithEmptySuffixForUnnamedProfile [

	| unnamedProfile wizard window |
	unnamedProfile := OPUMLProfile new.
	wizard := OPUmlProfileGeneratorWizard on: unnamedProfile.
	window := wizard open.
	[
		self assert: window title equals: 'Generate code for profile '.
		self assert: window initialExtent equals: 500 @ 195 ] ensure: [ window close ]
]

{ #category : 'tests' }
OPUmlProfileGeneratorWizardTest >> testWindowOpensWithExpectedTitleAndBounds [

	| profile wizard window |
	profile := OPUMLProfile new
		           name: 'Sample';
		           yourself.
	wizard := OPUmlProfileGeneratorWizard on: profile.
	window := wizard open.
	[
		self assert: window title equals: 'Generate code for profile Sample'.
		self assert: window initialExtent equals: 500 @ 195 ] ensure: [ window close ]
]
