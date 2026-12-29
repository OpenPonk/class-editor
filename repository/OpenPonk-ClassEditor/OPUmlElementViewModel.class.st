"
I am the abstract base ViewModel for all UML elements in the class editor. I handle structural lookups (like finding the owning package hierarchy), stereotype application logic, and provide standard Magritte descriptions (name, visibility, comments) for the UI forms.
"
Class {
	#name : 'OPUmlElementViewModel',
	#superclass : 'OPViewModel',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlElementViewModel class >> commonModelClassPrefix [

	^ 'OPUML'
]

{ #category : 'testing' }
OPUmlElementViewModel class >> isAbstract [

	^ self = OPUmlElementViewModel
]

{ #category : 'testing' }
OPUmlElementViewModel class >> isValidMultiplicityString: aString [

	self parseMultiplicityString: aString ifInvalid: [ ^ false ].
	^ true
]

{ #category : 'accessing' }
OPUmlElementViewModel class >> modelClass [ ^ OPUMLElement
]

{ #category : 'private' }
OPUmlElementViewModel class >> parseMultiplicityRange: aString ifInvalid: anInvalidBlock [

	| parts lower upperPart upper |
	parts := aString splitOn: '..'.
	parts size = 2 ifFalse: [ ^ anInvalidBlock value ].
	lower := self parseNonNegativeInteger: parts first ifInvalid: [ ^ anInvalidBlock value ].
	upperPart := parts second trimBoth.
	upperPart = '*' ifTrue: [
			^ {
				  lower.
				  '*' } ].
	upper := self parseNonNegativeInteger: upperPart ifInvalid: [ ^ anInvalidBlock value ].
	upper < lower ifTrue: [ ^ anInvalidBlock value ].
	^ {
		  lower.
		  upper }
]

{ #category : 'parsing' }
OPUmlElementViewModel class >> parseMultiplicityString: aString ifInvalid: anInvalidBlock [

	| trimmed singleValue |
	aString isString ifFalse: [ ^ anInvalidBlock value ].
	trimmed := aString trimBoth.
	trimmed ifEmpty: [ ^ anInvalidBlock value ].
	trimmed = '*' ifTrue: [ ^ #( 0 '*' ) ].
	(trimmed includesSubstring: '..') ifTrue: [ ^ self parseMultiplicityRange: trimmed ifInvalid: anInvalidBlock ].
	singleValue := self parseNonNegativeInteger: trimmed ifInvalid: [ ^ anInvalidBlock value ].
	^ {
		  singleValue.
		  singleValue }
]

{ #category : 'private' }
OPUmlElementViewModel class >> parseNonNegativeInteger: aString ifInvalid: anInvalidBlock [

	| trimmed |
	trimmed := aString trimBoth.
	(trimmed isNotEmpty and: [ trimmed allSatisfy: #isDigit ]) ifFalse: [ ^ anInvalidBlock value ].
	^ trimmed asInteger
]

{ #category : 'enumerating' }
OPUmlElementViewModel >> allOwnedElementsInModelDo: aBlock [
	"Evaluate aBlock for every UML model element in this element's root UML model."

	| rootModel |
	rootModel := self model.
	(rootModel isKindOf: OPUMLMetaElement) ifFalse: [ ^ self ].
	[ rootModel owner isNotNil ] whileTrue: [ rootModel := rootModel owner ].
	aBlock value: rootModel.
	rootModel allOwnedElements do: aBlock
]

{ #category : 'enumerating' }
OPUmlElementViewModel >> allTypeElements [

	^ Set empty
]

{ #category : 'stereotypes' }
OPUmlElementViewModel >> applyStereotype: aStereotypeModel to: aModel [

	| targetStereotypeName stereotypeInstance |
	targetStereotypeName := (aStereotypeModel isKindOf: OPUMLStereotype)
		                        ifTrue: [ aStereotypeModel name ]
		                        ifFalse: [ aStereotypeModel umlClassName ].
	(aModel appliedStereotypes anySatisfy: [ :each | each umlClassName = targetStereotypeName ]) ifTrue: [ ^ self ].
	[ aModel appliedStereotypes isNotEmpty ] whileTrue: [ aModel unapplyStereotype: aModel appliedStereotypes first ].
	stereotypeInstance := (aStereotypeModel isKindOf: OPUMLStereotype)
		                      ifTrue: [ aStereotypeModel implementationClass new ]
		                      ifFalse: [ aStereotypeModel ].
	aModel applyStereotype: stereotypeInstance.
	self announcer announce: OPElementFormNeedsRebuild new
]

{ #category : 'accessing' }
OPUmlElementViewModel >> auxiliaryRemovalCommandsIn: aProjectController [
	| modelObj commands allElements attributesToNil |
	modelObj := self model.
	(modelObj isNil or: [ aProjectController isNil or: [ (modelObj oclIsKindOf: #Type) not ] ])
		ifTrue: [ ^ #() ].

	commands := OrderedCollection new.
	allElements := IdentitySet new.
	aProjectController project models do: [ :rootModel |
		OPUmlCommonTypesFactory collectAllElementsFrom: rootModel into: allElements ].

	"Nulovat pouze samostatné atributy tříd a datových typů. Konce asociací se nesmí nulovat, ty se mažou kaskádově s celou asociací."
	attributesToNil := allElements select: [ :each |
		(each isKindOf: OPUMLProperty)
			and: [ (each respondsTo: #association)
				and: [ each association isNil
				and: [ each type == modelObj ] ] ] ].

	attributesToNil do: [ :referencingProperty |
		| propVm |
		propVm := aProjectController viewModelRegistry viewModelFor: referencingProperty.
		commands add: (OPPropertyChangeCommand
			viewModel: propVm
			selector: #type
			oldValue: modelObj
			newValue: nil) ].
	^ commands
]

{ #category : 'undo/redo' }
OPUmlElementViewModel >> commandForProperty: aSymbol accessor: anAccessor oldValue: anOldValue newValue: aNewValue [

	aSymbol = #appliedStereotype ifTrue: [ ^ OPUmlChangeStereotypeCommand viewModel: self accessor: anAccessor newValue: aNewValue ].
	^ super
		  commandForProperty: aSymbol
		  accessor: anAccessor
		  oldValue: anOldValue
		  newValue: aNewValue
]

{ #category : 'accessing' }
OPUmlElementViewModel >> creationPriority [
	"Default creation priority for UML diagram nodes (lower value renders first)."
	^ 10
]

{ #category : 'forms' }
OPUmlElementViewModel >> descriptionComment [
	<magritteDescription>
	^ MAMemoDescription new
		  required: false;
		  accessor: (MAPluggableAccessor
				   read: [ :me |
					   me model ownedComments
						   ifEmpty: [ '' ]
						   ifNotEmpty: [ :oc | oc first body asString ] ]
				   write: [ :me :newValue |
					   newValue asString
						   ifEmpty: [ me model ownedComments: OrderedCollection new ]
						   ifNotEmpty: [
							   me model ownedComments ifEmpty: [
									   me model ownedComments add: OPUMLComment new ].
							   me model ownedComments first body: newValue asString ].
					   self modelChanged ]);
		  label: 'Comment';
		  priority: 100;
		  lineCount: 10;
		  yourself
]

{ #category : 'forms' }
OPUmlElementViewModel >> descriptionModelInfo [
	<magritteDescription>
	^ MAStringDescription new
		beReadOnly;
		accessor: (MAPluggableAccessor read: [ :me | '' ] write: [ :me :newValue |  ]);
		label: self nameOfType;
		priority: 0;
		yourself
]

{ #category : 'forms' }
OPUmlElementViewModel >> descriptionName [
	<magritteDescription>
	^ MAStringDescription new
		accessor: (self descriptionAccessor: #name);
		label: 'Name';
		priority: 1;
		yourself
]

{ #category : 'magritte-descriptions' }
OPUmlElementViewModel >> descriptionStereotypeAttributes [
	<magritteDescription>
	| stereotypeDescriptions |
	stereotypeDescriptions := (OPUmlStereotypeDescriptions for: self) descriptions.
	stereotypeDescriptions ifEmpty: [ ^ nil ].
	^ MAPriorityContainer new
		priority: 5;
		addAll: stereotypeDescriptions;
		yourself
]

{ #category : 'forms' }
OPUmlElementViewModel >> descriptionStereotypeContent [

	| names stereotypes |
	stereotypes := (self modelRootViewModel model profileApplications
		                ifEmpty: [ ^ nil ]
		                ifNotEmpty: [ :applications |
		                applications flatCollect: [ :each | self stereotypesIn: each appliedProfile for: self model ] ]) sorted: [
		               :firstStereotype
		               :secondStereotype | firstStereotype name <= secondStereotype name ].
	names := stereotypes asArray collect: [ :each | each name -> each name ].
	^ MASingleOptionDescription new
		  optionsAndLabels: { (nil -> '') } , names;
		  accessor: (OPUmlStereotypeAccessor
				   read: [ :me | me model appliedStereotypes ifEmpty: [ nil ] ifNotEmpty: [ :col | col first umlClassName ] ]
				   write: [ :me :newValue |
						   newValue
							   ifNil: [ me removeStereotypesIn: me model ]
							   ifNotNil: [ me applyStereotype: (stereotypes detect: [ :each | each name = newValue ]) to: me model ] ]);
		  label: 'Stereotype';
		  priority: 4;
		  yourself
]

{ #category : 'forms' }
OPUmlElementViewModel >> descriptionVisibility [
	<magritteDescription>
	^ MASingleOptionDescription new
		  optionsAndLabels: {
				  (nil -> '').
				  (OPUMLVisibilityKind public -> 'public').
				  (OPUMLVisibilityKind protected -> 'protected').
				  (OPUMLVisibilityKind private -> 'private').
				  (OPUMLVisibilityKind new package -> 'package') };
		  reference: MAStringDescription new;
		  accessor: (MAPluggableAccessor
				   read: [ :me | me model visibility ]
				   write: [ :me :newValue |
					   me model visibility: newValue.
					   self modelChanged ]);
		  label: 'Visibility';
		  priority: 8;
		  beSorted;
		  yourself
]

{ #category : 'accessing' }
OPUmlElementViewModel >> findOwningPackageFor: aModel [

	| current |
	(aModel isKindOf: OPUMLMetaElement) ifFalse: [ ^ nil ].
	current := aModel owner.
	[ current isNotNil ] whileTrue: [
			(current oclIsKindOf: #Package) ifTrue: [ ^ current ].
			current := current owner ].
	^ nil
]

{ #category : 'accessing' }
OPUmlElementViewModel >> findParentViewModel [

	self registry ifNil: [ ^ nil ].
	self model ifNil: [ ^ nil ].
	self model owner ifNotNil: [ :ownerModel | ^ self registry viewModelFor: ownerModel ].
	^ self registry projectViewModel
]

{ #category : 'printing' }
OPUmlElementViewModel >> modelDisplayStringOn: aStream [

	self model name ifNotNil: [ :theName |
			theName ifNotEmpty: [ :theFilledName |
					aStream
						nextPutAll: theFilledName;
						space ] ].
	aStream nextPutAll: '('.
	(self model respondsTo: #appliedStereotypes) ifTrue: [
			self model appliedStereotypes ifNotEmpty: [ :stereotypes |
					aStream nextPutAll: stereotypes first umlClassName.
					aStream nextPutAll: ')'.
					^ self ] ].
	aStream
		nextPutAll: self model umlClassName;
		nextPutAll: ')'
]

{ #category : 'accessing' }
OPUmlElementViewModel >> modelType [

	^ OPModelObjectType
		  named: (self model umlClassName splitCamelCase joinUsing: ' ')
		  withSubtypes: ((self model appliedStereotypes collect: [ :eachStereotype |
					    OPModelObjectType named: (String streamContents: [ :s |
								     s nextPut: $«.
								     s nextPutAll: eachStereotype umlClassName.
								     s nextPut: $» ]) ]) ifEmpty: [ { (OPModelObjectType named: '(without stereotypes)') } ])
]

{ #category : 'accessing' }
OPUmlElementViewModel >> packageViewModel [

	^ self parentViewModel ifNotNil: [ :parent |
			  parent = self registry projectViewModel ifFalse: [
				  parent packageViewModel ] ]
]

{ #category : 'accessing' }
OPUmlElementViewModel >> parentPackageViewModel [

	^ self parentViewModel ifNotNil: [ :parent |
			  parent = self registry projectViewModel ifFalse: [
				  parent packageViewModel ] ]
]

{ #category : 'registering' }
OPUmlElementViewModel >> registerModelIn: aParentModel [
	(aParentModel respondsTo: #packagedElements)
		ifTrue: [ ^ aParentModel packagedElements add: self model ].
	super registerModelIn: aParentModel
]

{ #category : 'stereotypes' }
OPUmlElementViewModel >> removeStereotypesIn: aModel [
	aModel appliedStereotypes ifEmpty: [ ^ self ].
	[ aModel appliedStereotypes isNotEmpty ]
		whileTrue: [ aModel unapplyStereotype: aModel appliedStereotypes first ].
	self announcer announce: OPElementFormNeedsRebuild new
]

{ #category : 'stereotypes' }
OPUmlElementViewModel >> stereotypesIn: aProfile for: aModel [

	^ ((OPUmlClassEditorPlugin allStereotypesInProfile: aProfile) reject: #isAbstract) select: [ :stereo |
			  stereo allAttributes anySatisfy: [ :each |
				  each name isNotNil and: [
					  (each name beginsWith: 'base_') and: [ each type isNotNil and: [ aModel oclIsKindOf: each type name ] ] ] ] ]
]

{ #category : 'validation' }
OPUmlElementViewModel >> validateProperty: aProperty [

	aProperty ifNil: [ ^ self ].
	(aProperty association isNotNil and: [
		 (aProperty type isKindOf: OPUMLMetaElement) not or: [ (aProperty type oclIsKindOf: #Classifier) not ] ]) ifTrue: [
		self validationFailedAssociationPropertyWithoutClassifierType: aProperty ].
	aProperty owner ifNil: [ self validationFailedPropertyWithoutOwner: aProperty ]
]

{ #category : 'validation' }
OPUmlElementViewModel >> validationFailedAssociationPropertyWithoutClassifierType: aProperty [

	OPModelInvalid signal: (String streamContents: [ :s |
				 s << 'Property "' << aProperty name asString << '" has type ' << aProperty type asString << ' although it is part of '
				 << aProperty association asString ]).
	aProperty opposite ifNotNil: [ :oppositeEnd |
		oppositeEnd owningClass ifNotNil: [ :oppositeOwner | aProperty type: oppositeOwner ] ]
]

{ #category : 'validation' }
OPUmlElementViewModel >> validationFailedPropertyWithoutOwner: aProperty [
	OPModelInvalid signal: (String streamContents: [ :s |
			 s << 'Property "' << aProperty name asString << '" with type '
			 << aProperty type asString << ' has no owner' ]).
	aProperty type ifNil: [ ^ self ].
	aProperty owningClass: aProperty type
]

{ #category : 'private' }
OPUmlElementViewModel >> writeMultiplicityFrom: aString to: aProperty [

	| values |
	values := self class
		          parseMultiplicityString: aString
		          ifInvalid: [ MAValidationError signal: 'Invalid multiplicity: ' , aString asString ].
	(aProperty lowerValue isKindOf: OPUMLLiteralInteger) ifFalse: [ aProperty lowerValue: OPUMLLiteralInteger new ].
	(aProperty upperValue isKindOf: OPUMLLiteralUnlimitedNatural) ifFalse: [ aProperty upperValue: OPUMLLiteralUnlimitedNatural new ].
	aProperty lowerValue value: values first.
	aProperty upperValue value: values second
]
