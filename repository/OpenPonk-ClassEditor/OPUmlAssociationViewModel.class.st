"
I act as the ViewModel for a UML Association. I manage the domain logic for connecting source and target classifiers, updating end multiplicities and navigability, handling stereotype applications, and swapping association directions.
"
Class {
	#name : 'OPUmlAssociationViewModel',
	#superclass : 'OPUmlElementViewModel',
	#traits : 'OPTUmlPackageableElementViewModel',
	#classTraits : 'OPTUmlPackageableElementViewModel classTrait',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlAssociationViewModel class >> modelClass [ ^ OPUMLAssociation
]

{ #category : 'construction' }
OPUmlAssociationViewModel >> attachModelFrom: sourceViewModel to: targetViewModel [

	self model memberEnds ifNotEmpty: [ ^ self ].
	self model memberEnds add: (OPUMLProperty new
			 owningAssociation: self model;
			 name: ((sourceViewModel model name ifNil: [ '' ]) uncapitalized copyReplaceAll: String cr with: String space);
			 type: sourceViewModel model).
	self model memberEnds add: (OPUMLProperty new
			 owningAssociation: self model;
			 name: ((targetViewModel model name ifNil: [ '' ]) uncapitalized copyReplaceAll: String cr with: String space);
			 type: targetViewModel model)
]

{ #category : 'testing' }
OPUmlAssociationViewModel >> canSwitchSourceAndTarget [

	^ self model isNotNil and: [ self model memberEnds size >= 2 ]
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> childrenModels [

	^ self model ownedEnds asArray
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> creationPriority [
	"Edges must be created and rendered after connected nodes."
	^ 20
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> dependentElements [

	| dependents |
	dependents := (self model memberEnds select: [ :each | each owningClass isNotNil ]) asSet.
	self allOwnedElementsInModelDo: [ :element |
			((element oclIsKindOf: #Association) and: [
				 element ~= self model and: [ element memberEnds anySatisfy: [ :end | end type = self model ] ] ]) ifTrue: [
				dependents add: element ] ].
	^ dependents asArray
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> dependingOnElements [

	^ super dependingOnElements
	  , (self model memberEnds collect: [ :each | each type ])
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionActionSwitchSourceTarget [

	<magritteDescription>
	| description |
	self canSwitchSourceAndTarget ifFalse: [ ^ nil ].
	description := OPMAActionDescription new.
	description
		action: [ self switchSourceAndTarget ];
		label: 'Switch source/target';
		priority: 9.05.
	^ description
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionIsDerived [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isDerived);
		label: 'Is Derived';
		priority: 7;
		yourself
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionSeparator [
	<magritteDescription>
	^ MAPriorityContainer new priority: 9
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionSourceEnd [
	<magritteDescription>
	^ MAPriorityContainer new
		priority: 9.1;
		addAll:
			(OPUmlPropertyMagritteDescriptions
				reader: [ :me | me model memberEnds first ]
				labelPrefix: 'Source ') magritteDescription
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionStereotype [

	<magritteDescription>
	^ self descriptionStereotypeContent
]

{ #category : 'forms' }
OPUmlAssociationViewModel >> descriptionTargetEnd [
	<magritteDescription>
	^ MAPriorityContainer new
		priority: 9.2;
		addAll:
			(OPUmlPropertyMagritteDescriptions
				reader: [ :me | me model memberEnds second ]
				labelPrefix: 'Target ') magritteDescription
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> icon [ ^ OPUmlIcons directedAssociationIcon
]

{ #category : 'printing' }
OPUmlAssociationViewModel >> modelDisplayStringOn: aStream [

	self model name ifNotNil: [ :name |
			name ifNotEmpty: [
					aStream nextPutAll: name.
					aStream space ] ].
	self model memberEnds size = 2 ifTrue: [
			| sourceName targetName |
			sourceName := (self model memberEnds first type ifNotNil: [ :type | type name ]) ifNil: [ '?' ].
			targetName := (self model memberEnds second type ifNotNil: [ :type | type name ]) ifNil: [ '?' ].
			aStream nextPutAll: '['.
			aStream nextPutAll: (sourceName truncateWithElipsisTo: 20).
			aStream nextPutAll: ' -> '.
			aStream nextPutAll: (targetName truncateWithElipsisTo: 20).
			aStream nextPutAll: ']' ].
	aStream space.
	aStream nextPutAll: '('.
	aStream nextPutAll: self model umlClassName.
	aStream nextPutAll: ')'
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> modelSource [

	^ self model memberEnds ifNotEmpty: [ :memberEnds |
		  memberEnds first type ]
]

{ #category : 'accessing' }
OPUmlAssociationViewModel >> modelTarget [

	^ self model memberEnds size > 1
		  ifTrue: [ self model memberEnds second type ]
		  ifFalse: [ nil ]
]

{ #category : 'construction' }
OPUmlAssociationViewModel >> registerModelIn: aParentModel [
	aParentModel ifNotNil: [ aParentModel packagedElements add: self model ]
]

{ #category : 'initialization' }
OPUmlAssociationViewModel >> restoreEndpointsWithSource: aSourceModel target: aTargetModel [
	"UML association memberEnds are managed as independent properties and do not require palette-style re-attachment."
	^ self
]

{ #category : 'actions' }
OPUmlAssociationViewModel >> switchSourceAndTarget [

	| reordered |
	self canSwitchSourceAndTarget ifFalse: [ ^ self ].
	reordered := self model memberEnds asArray.
	reordered swap: 1 with: 2.
	self model memberEnds: reordered.

	self announcer announce: OPAssociationEndsSwapped new.
	self announcer announce: OPElementFormNeedsRebuild new.
	self modelChanged
]

{ #category : 'validation' }
OPUmlAssociationViewModel >> validate [

	super validate.
	self validateMemberEndCount.
	self model memberEnds do: [ :each | self validateProperty: each ]
]

{ #category : 'validation' }
OPUmlAssociationViewModel >> validateMemberEndCount [

	self model memberEnds size = 2 ifTrue: [ ^ self ].

	OPModelInvalid signal: (String streamContents: [ :s |
			 s << self model asString << '" has '
			 << self model memberEnds size asString
			 << ' memberEnds instead of 2' ])
]

{ #category : 'parsing' }
OPUmlAssociationViewModel >> writeMultiplicityFrom: aString to: aProperty [
	| values |
	(aString includesSubstring: '..')
		ifTrue: [ | split |
			split := aString splitOn: '..'.
			values := {split first asNumber.
			split second = '*'
				ifTrue: [ '*' ]
				ifFalse: [ split second asNumber ]} ]
		ifFalse: [ aString = '*'
				ifTrue: [ values := #(0 '*') ]
				ifFalse: [ values := {aString asNumber.
					aString asNumber} ] ].
	aProperty lowerValue ifNil: [ aProperty lowerValue: OPUMLLiteralInteger new ].
	aProperty upperValue ifNil: [ aProperty upperValue: OPUMLLiteralUnlimitedNatural new ].
	aProperty lowerValue value: values first.
	aProperty upperValue value: values second
]

{ #category : 'parsing' }
OPUmlAssociationViewModel >> writeNavigability: isNavigable to: aProperty [

	isNavigable
		ifTrue: [
				| oppositeType |
				oppositeType := aProperty opposite ifNotNil: [ :oppositeEnd | oppositeEnd type ].
				(oppositeType isNotNil and: [ oppositeType oclIsKindOf: #Class ])
					ifTrue: [
							aProperty owningClass: oppositeType.
							aProperty owningAssociation: nil ]
					ifFalse: [
							aProperty owningClass: nil.
							aProperty owningAssociation: aProperty association.
							aProperty association ifNotNil: [ :assoc | assoc navigableOwnedEnds add: aProperty ] ] ]
		ifFalse: [
				aProperty association ifNotNil: [ :assoc | assoc navigableOwnedEnds remove: aProperty ifAbsent: [ ] ].
				aProperty owningClass: nil.
				aProperty owningAssociation: aProperty association ].
	self announcer announce: OPUmlNavigabilityChanged new
]
