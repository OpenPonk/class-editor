"
I am the ViewModel for UML Properties (attributes) belonging to a UML Class. I manage properties like types, multiplicity, default values, uniqueness, and navigability representations in the Magritte forms.
"
Class {
	#name : 'OPUmlClassPropertyViewModel',
	#superclass : 'OPUmlClassItemViewModel',
	#instVars : [
		'savedAssociation',
		'savedMemberEndIndex'
	],
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlClassPropertyViewModel class >> modelClass [ ^ OPUMLProperty
]

{ #category : 'accessing' }
OPUmlClassPropertyViewModel >> availableTypeNames [

	| names |
	names := self establishedTypeNames copy.
	self modelRootViewModel ifNotNil: [ :rootViewModel |
		names addAll: (rootViewModel allTypeElements collect: #name thenSelect: #isNotNil) ].
	^ names asArray sorted: [ :a :b | a <= b ]
]

{ #category : 'removing' }
OPUmlClassPropertyViewModel >> basicRemoveModel [

	savedAssociation := self model association.
	savedMemberEndIndex := savedAssociation ifNotNil: [ :association | association memberEnds asArray indexOf: self model ].
	self model owningAssociation: nil.
	self model association: nil.
	super basicRemoveModel
]

{ #category : 'construction' }
OPUmlClassPropertyViewModel >> createModelIn: aClass [

	^ (super createModelIn: aClass)
		  name: self placeholderName;
		  yourself
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionDefaultValue [

	<magritteDescription>
	^ OPUmlPropertyMagritteDescriptions
		  descriptionDefaultValueForReader: [ :propertyViewModel | propertyViewModel model ]
		  label: 'Default Value'
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionIsDerived [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isDerived);
		label: 'Is Derived';
		priority: 15;
		yourself
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionIsOrdered [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isOrdered);
		label: 'Is Ordered';
		priority: 35;
		yourself
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionIsReadOnly [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isReadOnly);
		label: 'Is Read Only';
		priority: 14;
		yourself
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionIsUnique [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isUnique);
		label: 'Is Unique';
		priority: 36;
		yourself
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionMultiplicity [

	<magritteDescription>
	^ OPUmlPropertyMagritteDescriptions descriptionMultiplicityForReader: [ :propertyViewModel | propertyViewModel model ]
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> descriptionType [

	<magritteDescription>
	| description writeBlock isAssociationEnd |
	description := MAStringDescription new.

	isAssociationEnd := self model isNotNil and: [ (self model respondsTo: #association) and: [ self model association isNotNil ] ].

	writeBlock := isAssociationEnd
		              ifTrue: [
				              description beReadOnly.
				              [ :me :newValue |  ] ]
		              ifFalse: [
				              [ :me :newValue |
					              me model ifNotNil: [ :targetModel |
							              newValue ifEmpty: [ targetModel type: nil ] ifNotEmpty: [ targetModel type: (self typeNamed: newValue) ].
							              self modelRootViewModel ifNotNil: [ :rootViewModel |
								              rootViewModel model ifNotNil: [ :rootModel | OPUmlCommonTypesFactory removeUnusedTypesFrom: rootModel ] ].
							              self modelChanged ] ] ].

	description
		accessor: (MAPluggableAccessor
				 read: [ :me |
						 (me model isNotNil and: [ me model type isNotNil ])
							 ifTrue: [ me model type name ]
							 ifFalse: [ '' ] ]
				 write: writeBlock);
		label: 'Type';
		priority: 5.

	description propertyAt: #entryCompletion put: self typeCompletion.
	^ description
]

{ #category : 'accessing' }
OPUmlClassPropertyViewModel >> establishedTypeNames [

	| names rootModel |
	names := Set new.
	names addAll: OPUMLXMISpecsStorage primitivesMap keys.
	names addAll: OPUmlCommonTypesFactory typeNames.
	self modelRootViewModel ifNotNil: [ :rootViewModel |
			rootModel := rootViewModel model.
			((rootModel isKindOf: OPUMLMetaElement) and: [ rootModel oclIsKindOf: #Package ]) ifTrue: [
					names addAll: (rootModel ownedTypes
							 select: [ :each |
									 each name isNotNil and: [
										 (each oclIsKindOf: #Class) or: [ (each oclIsKindOf: #Enumeration) or: [ each oclIsKindOf: #Interface ] ] ] ]
							 thenCollect: #name) ] ].
	^ names
]

{ #category : 'accessing' }
OPUmlClassPropertyViewModel >> icon [ ^ OPUmlIcons attributeIcon
]

{ #category : 'testing' }
OPUmlClassPropertyViewModel >> isRemovable [

	^ super isRemovable and: [ self model isNil or: [ self model association isNil ] ]
]

{ #category : 'accessing' }
OPUmlClassPropertyViewModel >> placeholderName [

	| words |
	(self model isNil or: [ self model type isNil or: [ self model type name isNil or: [ self model type name isEmpty ] ] ]) ifTrue: [
		^ 'attribute' ].
	words := ((self model type name select: [ :each | each isAlphaNumeric or: [ each isSeparator ] ]) splitOn: [ :each |
		          each isSeparator ]) reject: #isEmpty.
	words ifEmpty: [ ^ 'attribute' ].
	^ String streamContents: [ :s |
			  s << words first first asLowercase asString.
			  s << words first allButFirst asString.
			  words allButFirstDo: [ :eachWord | s << eachWord capitalized ] ]
]

{ #category : 'registering' }
OPUmlClassPropertyViewModel >> registerModelIn: aParentModel [

	(aParentModel isKindOf: OPUMLMetaElement) ifTrue: [
			(#( StructuredClassifier DataType Interface Artifact Signal ) anySatisfy: [ :metaClass | aParentModel oclIsKindOf: metaClass ])
				ifTrue: [
						aParentModel ownedAttributes add: self model.
						savedAssociation ifNotNil: [ :association |
								self model association: association.
								self restoreMemberEndPositionIn: association ].
						^ self ].
			(aParentModel oclIsKindOf: #Association) ifTrue: [
					self model owningAssociation: aParentModel.
					^ self ] ].
	AssertionFailure signal: 'Unsupported parent model: ' , aParentModel printString
]

{ #category : 'private' }
OPUmlClassPropertyViewModel >> restoreMemberEndPositionIn: anAssociation [

	| reordered targetIndex |
	reordered := anAssociation memberEnds asOrderedCollection.
	targetIndex := savedMemberEndIndex min: reordered size.
	(reordered indexOf: self model) = targetIndex ifTrue: [ ^ self ].
	reordered remove: self model.
	reordered add: self model beforeIndex: targetIndex.
	anAssociation memberEnds: reordered
]

{ #category : 'forms' }
OPUmlClassPropertyViewModel >> typeCompletion [

	| completion |
	completion := EntryCompletion new.

	completion dataSourceBlock: [ :currText |
			| token allNames prefixMatches substringMatches combinedMatches |
			token := currText asString trimBoth.
			token ifEmpty: [ #(  ) ] ifNotEmpty: [
					allNames := self availableTypeNames.
					prefixMatches := (allNames select: [ :each | each beginsWith: token caseSensitive: false ]) asSortedCollection asArray.
					substringMatches := (allNames select: [ :each |
						                     (each includesSubstring: token caseSensitive: false) and: [ (prefixMatches includes: each) not ] ])
						                    asSortedCollection asArray.
					combinedMatches := prefixMatches , substringMatches.
					combinedMatches first: (combinedMatches size min: 30) ] ].

	completion filterBlock: [ :candidate :token |
			| cleanToken isTemporaryCandidate |
			cleanToken := token asString trimBoth.
			cleanToken isNotEmpty and: [
					isTemporaryCandidate := candidate = cleanToken and: [ (self establishedTypeNames includes: candidate) not ].
					isTemporaryCandidate not and: [ candidate includesSubstring: cleanToken caseSensitive: false ] ] ].

	^ completion
]

{ #category : 'accessing' }
OPUmlClassPropertyViewModel >> typeNamed: aName [

	| rootModel commonTypesPackage newDataType |
	OPUMLXMISpecsStorage primitivesMap at: aName ifPresent: [ :primitiveType | ^ primitiveType ].
	self modelRootViewModel allTypeElements detect: [ :each | each name = aName ] ifFound: [ :foundType | ^ foundType ].
	rootModel := self modelRootViewModel ifNotNil: [ :viewModel | viewModel model ].
	((rootModel isKindOf: OPUMLMetaElement) and: [ rootModel oclIsKindOf: #Package ]) ifTrue: [
			commonTypesPackage := rootModel nestedPackages
				                      detect: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ]
				                      ifNone: [
						                      | createdPackage |
						                      createdPackage := OPUmlCommonTypesFactory new commonTypesPackage.
						                      rootModel packagedElements add: createdPackage.
						                      createdPackage ].
			commonTypesPackage ownedTypes detect: [ :each | each name = aName ] ifFound: [ :existingType | ^ existingType ].
			newDataType := OPUMLDataType new.
			newDataType name: aName.
			commonTypesPackage packagedElements add: newDataType.
			^ newDataType ].
	newDataType := OPUMLDataType new.
	newDataType name: aName.
	^ newDataType
]

{ #category : 'validation' }
OPUmlClassPropertyViewModel >> validate [

	super validate.
	self validateProperty: self model
]
