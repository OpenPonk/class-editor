"
I am a Spec wizard presenter guiding the user through the process of compiling and generating Pharo classes and extension methods from a designed UML Profile model.
"
Class {
	#name : 'OPUmlProfileGeneratorWizard',
	#superclass : 'SpPresenter',
	#instVars : [
		'profile',
		'prefixLabel',
		'prefixInput',
		'packageLabel',
		'packageInput',
		'generateButton',
		'uriLabel',
		'uriInput',
		'validationLabel'
	],
	#category : 'OpenPonk-ClassEditor-UI',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'UI'
}

{ #category : 'layout' }
OPUmlProfileGeneratorWizard class >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: #prefixLabel width: 110;
				   add: #prefixInput;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: #packageLabel width: 110;
				   add: #packageInput;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: #uriLabel width: 110;
				   add: #uriInput;
				   yourself)
		  expand: false;
		  add: #validationLabel expand: false;
		  add: (SpBoxLayout newLeftToRight
				   add: SpBoxLayout newTopToBottom;
				   add: #generateButton width: 120;
				   yourself)
		  height: self buttonHeight;
		  yourself
]

{ #category : 'example' }
OPUmlProfileGeneratorWizard class >> example [
	self openOn: (OPUMLProfile new name: 'Pro')
]

{ #category : 'instance creation' }
OPUmlProfileGeneratorWizard class >> openOn: aProfile [

	^ (self on: aProfile) open
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> canGenerate [

	^ self isValidClassPrefix and: [
			  self isValidPackageName and: [
				  self isValidProfileUri and: [ self isValidProfileName and: [ self invalidProfileElementMessage isNil ] ] ] ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> classPrefix [

	^ prefixInput text asString trimBoth
]

{ #category : 'initialization' }
OPUmlProfileGeneratorWizard >> connectPresenters [

	prefixInput whenTextChangedDo: [ :text | self updateGenerateButtonState ].
	packageInput whenTextChangedDo: [ :text | self updateGenerateButtonState ].
	uriInput whenTextChangedDo: [ :text | self updateGenerateButtonState ].
	generateButton action: [ self generate ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> defaultClassPrefix [

	| currentPrefix |
	profile ifNil: [ ^ '' ].
	currentPrefix := profile implementationPrefix.
	(currentPrefix isNotNil and: [ currentPrefix ~= 'XYZ' and: [ currentPrefix isNotEmpty ] ]) ifTrue: [ ^ currentPrefix ].
	^ self sanitizeClassPrefixFrom: profile name
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> defaultPackageName [

	| currentPackage sanitizedName |
	profile ifNil: [ ^ '' ].
	currentPackage := profile implementationPackage.
	(currentPackage isNotNil and: [ currentPackage ~= 'Unclassified' and: [ currentPackage isNotEmpty ] ]) ifTrue: [
		^ currentPackage ].
	profile name ifNil: [ ^ '' ].
	sanitizedName := profile name substrings joinUsing: '-'.
	^ sanitizedName ifEmpty: [ '' ] ifNotEmpty: [ sanitizedName , '-Profile' ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> defaultProfileUri [

	| currentUri sanitizedName |
	profile ifNil: [ ^ '' ].
	currentUri := profile URI.
	(currentUri isNotNil and: [ currentUri trimBoth isNotEmpty ]) ifTrue: [ ^ currentUri trimBoth ].
	sanitizedName := self sanitizeClassPrefixFrom: profile name.
	^ sanitizedName ifEmpty: [ '' ] ifNotEmpty: [ 'https://openponk.org/profiles/' , sanitizedName ]
]

{ #category : 'actions' }
OPUmlProfileGeneratorWizard >> generate [

	| browserWindow |
	browserWindow := (CBChangesBrowser changes: self generateChanges) open.
	self withWindowDo: [ :window | window close ].
	^ browserWindow
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> generateButton [

	^ generateButton
]

{ #category : 'actions' }
OPUmlProfileGeneratorWizard >> generateChanges [

	| generator targetPrefix targetPackage targetUri |
	self assert: self canGenerate.
	targetPrefix := self classPrefix.
	targetPackage := self packageName.
	targetUri := self profileUri.
	profile
		implementationPrefix: targetPrefix;
		implementationPackage: targetPackage;
		URI: targetUri.
	generator := OPUMLProfileGenerator new.
	generator sourceModel: profile.
	generator classPrefix: targetPrefix.
	generator packageName: targetPackage.
	^ generator generateAll
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> hasExistingProfileUri [

	^ profile isNotNil and: [ profile URI isNotNil and: [ profile URI trimBoth isNotEmpty ] ]
]

{ #category : 'initialization' }
OPUmlProfileGeneratorWizard >> initializePresenters [

	super initializePresenters.
	prefixLabel := self newLabel
		               label: 'Class Prefix:';
		               yourself.
	prefixInput := self newTextInput
		               text: self defaultClassPrefix;
		               yourself.
	packageLabel := self newLabel
		                label: 'Target Package:';
		                yourself.
	packageInput := self newTextInput
		                text: self defaultPackageName;
		                yourself.
	uriLabel := self newLabel
		            label: 'Profile URI:';
		            yourself.
	uriInput := self newTextInput
		            text: self defaultProfileUri;
		            yourself.
	validationLabel := self newLabel
		                   label: '';
		                   yourself.
	generateButton := self newButton
		                  label: 'Generate';
		                  yourself.
	self updateGenerateButtonState
]

{ #category : 'initialization' }
OPUmlProfileGeneratorWizard >> initializeWindow: aWindow [

	super initializeWindow: aWindow.
	aWindow
		title: 'Generate code for profile ' , ((profile ifNotNil: [ :p | p name ]) ifNil: [ '' ]);
		initialExtent: 500 @ 195
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> invalidIdentifierMessageForKind: aKindString name: aName [

	^ String streamContents: [ :stream |
			  stream << aKindString.
			  (aName isNil or: [ aName isEmpty ])
				  ifTrue: [ stream << ' name is required and ' ]
				  ifFalse: [
						  stream << ' '''.
						  stream << aName.
						  stream << ''' ' ].
			  stream << 'must start with an ASCII letter and use only ASCII letters, digits, and underscores.' ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> invalidProfileElementMessage [

	profile ifNil: [ ^ nil ].
	profile ownedStereotypes do: [ :eachStereotype |
			(self isValidIdentifierName: eachStereotype name) ifFalse: [
				^ self invalidIdentifierMessageForKind: 'Stereotype' name: eachStereotype name ].
			eachStereotype ownedAttributes
				reject: [ :eachAttribute | eachAttribute name isNotNil and: [ eachAttribute name beginsWith: 'base_' ] ]
				thenDo: [ :eachAttribute |
						(self isValidIdentifierName: eachAttribute name) ifFalse: [
							^ self invalidIdentifierMessageForKind: 'Stereotype attribute' name: eachAttribute name ] ] ].
	profile packagedElements select: [ :each | each oclIsKindOf: #Enumeration ] thenDo: [ :eachEnumeration |
			(self isValidIdentifierName: eachEnumeration name) ifFalse: [
				^ self invalidIdentifierMessageForKind: 'Enumeration' name: eachEnumeration name ].
			eachEnumeration ownedLiterals do: [ :eachLiteral |
					(self isValidIdentifierName: eachLiteral name) ifFalse: [
						^ self invalidIdentifierMessageForKind: 'Enumeration literal' name: eachLiteral name ] ] ].
	^ nil
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isAsciiAlphaNumeric: aCharacter [

	^ (self isAsciiLetter: aCharacter) or: [ aCharacter between: $0 and: $9 ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isAsciiIdentifierCharacter: aCharacter [

	^ (self isAsciiAlphaNumeric: aCharacter) or: [ aCharacter = $_ ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isAsciiLetter: aCharacter [

	^ (aCharacter between: $A and: $Z) or: [ aCharacter between: $a and: $z ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isValidClassPrefix [

	| prefix |
	prefix := self classPrefix.
	^ prefix isNotEmpty and: [
		  (prefix first between: $A and: $Z) and: [ prefix allSatisfy: [ :character | self isAsciiAlphaNumeric: character ] ] ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isValidIdentifierName: aString [

	^ aString isNotNil and: [
			  aString isNotEmpty and: [
				  (self isAsciiLetter: aString first) and: [ aString allSatisfy: [ :character | self isAsciiIdentifierCharacter: character ] ] ] ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isValidPackageName [

	| targetPackage |
	targetPackage := self packageName.
	^ targetPackage isNotEmpty and: [ targetPackage noneSatisfy: #isSeparator ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isValidProfileName [

	^ profile isNotNil and: [ profile name isNotNil and: [ profile name trimBoth isNotEmpty ] ]
]

{ #category : 'testing' }
OPUmlProfileGeneratorWizard >> isValidProfileUri [

	| targetUri |
	targetUri := self profileUri.
	^ targetUri isNotEmpty and: [ targetUri noneSatisfy: #isSeparator ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> packageInput [

	^ packageInput
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> packageName [

	^ packageInput text asString trimBoth
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> prefixInput [

	^ prefixInput
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> profile [
	^ profile
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> profile: anObject [

	profile := anObject.
	prefixInput ifNotNil: [ prefixInput text: self defaultClassPrefix ].
	packageInput ifNotNil: [ packageInput text: self defaultPackageName ].
	uriInput ifNotNil: [ uriInput text: self defaultProfileUri ].
	generateButton ifNotNil: [ self updateGenerateButtonState ]
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> profileUri [

	^ uriInput text asString trimBoth
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> sanitizeClassPrefixFrom: aString [

	| cleaned firstLetterIndex |
	aString ifNil: [ ^ '' ].
	cleaned := String streamContents: [ :stream |
			           | capitalizeNext |
			           capitalizeNext := true.
			           aString do: [ :character |
					           (self isAsciiAlphaNumeric: character)
						           ifTrue: [
								           stream nextPut: (capitalizeNext
										            ifTrue: [ character asUppercase ]
										            ifFalse: [ character ]).
								           capitalizeNext := false ]
						           ifFalse: [ capitalizeNext := true ] ] ].
	firstLetterIndex := cleaned findFirst: [ :character | self isAsciiLetter: character ].
	firstLetterIndex = 0 ifTrue: [ ^ '' ].
	^ (cleaned copyFrom: firstLetterIndex to: cleaned size) capitalized
]

{ #category : 'accessing - model' }
OPUmlProfileGeneratorWizard >> setModelBeforeInitialization: aProfile [

	profile := aProfile
]

{ #category : 'initialization' }
OPUmlProfileGeneratorWizard >> updateGenerateButtonState [

	generateButton enabled: self canGenerate.
	validationLabel label: self validationMessage
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> uriInput [

	^ uriInput
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> validationLabel [

	^ validationLabel
]

{ #category : 'accessing' }
OPUmlProfileGeneratorWizard >> validationMessage [

	self isValidClassPrefix ifFalse: [
			^ self classPrefix
				  ifEmpty: [ 'Class prefix is required.' ]
				  ifNotEmpty: [ 'Class prefix must start with an uppercase ASCII letter and use only ASCII letters and digits.' ] ].
	self isValidPackageName ifFalse: [
		^ self packageName ifEmpty: [ 'Target package is required.' ] ifNotEmpty: [ 'Target package must not contain whitespace.' ] ].
	self isValidProfileUri ifFalse: [
			^ self profileUri
				  ifEmpty: [ 'Profile URI is required to save and reload models using this profile.' ]
				  ifNotEmpty: [ 'Profile URI must not contain whitespace.' ] ].
	self isValidProfileName ifFalse: [ ^ 'Profile name is required.' ].
	self invalidProfileElementMessage ifNotNil: [ :elementMessage | ^ elementMessage ].
	self hasExistingProfileUri ifFalse: [ ^ 'Profile has no URI; the Profile URI above will be assigned when generating.' ].
	^ ''
]
