"
Unit tests for base UML element view model behavior, including stereotype application and removal, display formatting, model types, and property validation recovery.
"
Class {
	#name : 'OPUmlElementViewModelTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ClassEditor-Tests-ViewModels',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPUmlElementViewModelTest >> testApplyStereotypeToIsIdempotentForStereotypeModel [

	| umlClass stereotype classViewModel firstInstance rebuildCount |
	umlClass := OPUMLClass new name: 'Watch'.
	stereotype := ClClockProfileFactory profile ownedStereotype anyOne.
	classViewModel := OPUmlClassViewModel new model: umlClass.
	rebuildCount := 0.
	classViewModel announcer when: OPElementFormNeedsRebuild do: [ rebuildCount := rebuildCount + 1 ] for: self.

	classViewModel applyStereotype: stereotype to: umlClass.
	firstInstance := umlClass appliedStereotypes first.
	classViewModel applyStereotype: stereotype to: umlClass.

	self assert: umlClass appliedStereotypes size equals: 1.
	self assert: umlClass appliedStereotypes first identicalTo: firstInstance.
	self assert: rebuildCount equals: 1
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testApplyStereotypeToReplacesExistingAndAcceptsDirectInstance [

	| umlClass classViewModel directClock issueStereotype |
	umlClass := OPUMLClass new name: 'TrackedClass'.
	classViewModel := OPUmlClassViewModel new model: umlClass.
	directClock := ClClock new.

	classViewModel applyStereotype: directClock to: umlClass.
	self assert: umlClass appliedStereotypes first identicalTo: directClock.

	issueStereotype := IPIssuesProfileFactory profile ownedStereotype anyOne.
	classViewModel applyStereotype: issueStereotype to: umlClass.
	self assert: umlClass appliedStereotypes size equals: 1.
	self assert: umlClass appliedStereotypes first umlClassName equals: issueStereotype name
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testClassMetadataAndDefaultAllTypeElements [

	| elementViewModel |
	self assert: OPUmlElementViewModel commonModelClassPrefix equals: 'OPUML'.
	self assert: OPUmlElementViewModel modelClass equals: OPUMLElement.
	elementViewModel := OPUmlClassViewModel new model: (OPUMLClass new
			                     name: 'Plain';
			                     yourself).
	self assertEmpty: elementViewModel allTypeElements
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testDescriptionModelInfoAndVisibility [

	| umlClass classViewModel infoDescription visibilityDescription |
	umlClass := OPUMLClass new name: 'Person'.
	classViewModel := OPUmlClassViewModel new model: umlClass.

	infoDescription := classViewModel descriptionModelInfo.
	self assert: (infoDescription accessor read: classViewModel) equals: ''.
	infoDescription accessor write: 'ignored' to: classViewModel.
	self assert: infoDescription isReadOnly description: 'Model info description must be read-only'.

	visibilityDescription := classViewModel descriptionVisibility.
	visibilityDescription accessor write: OPUMLVisibilityKind public to: classViewModel.
	self assert: (visibilityDescription accessor read: classViewModel) equals: OPUMLVisibilityKind public.
	self assert: umlClass visibility equals: OPUMLVisibilityKind public
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testDescriptionStereotypeContentOptionsAreSortedAlphabetically [

	| testProject rootPackage umlClass customProfile testRegistry classViewModel description optionNames |
	testProject := OPProject new.
	rootPackage := OPUMLPackage new name: 'Root'.
	umlClass := OPUMLClass new name: 'Sample'.
	rootPackage packagedElements add: umlClass.
	customProfile := OPUMLProfile new name: 'UnsortedProfile'.
	#( 'Zeta' 'Alpha' 'Middle' ) do: [ :stereotypeName |
			| stereotype baseAttribute |
			stereotype := OPUMLStereotype new name: stereotypeName.
			baseAttribute := OPUMLProperty new
				                 name: 'base_Class';
				                 type: (OPUMLClass new name: 'Class');
				                 yourself.
			stereotype ownedAttributes add: baseAttribute.
			customProfile packagedElements add: stereotype ].
	rootPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: customProfile;
			 yourself).
	testProject addModel: rootPackage.
	testRegistry := OPViewModelRegistry forProject: testProject.
	classViewModel := testRegistry viewModelFor: umlClass.

	description := classViewModel descriptionStereotypeContent.
	self assert: description options first identicalTo: nil.
	optionNames := description options allButFirst.
	self assert: optionNames equals: #( 'Alpha' 'Middle' 'Zeta' )
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testDescriptionStereotypeContentWithoutAndWithAppliedProfile [

	| testProject rootPackage umlClass testRegistry classViewModel description |
	testProject := OPProject new.
	rootPackage := OPUMLPackage new name: 'Root'.
	umlClass := OPUMLClass new name: 'Timer'.
	rootPackage packagedElements add: umlClass.
	testProject addModel: rootPackage.
	testRegistry := OPViewModelRegistry forProject: testProject.
	classViewModel := testRegistry viewModelFor: umlClass.

	self
		assert: classViewModel descriptionStereotypeContent isNil
		description: 'Without applied profiles, stereotype description must be nil'.

	rootPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: ClClockProfileFactory profile;
			 yourself).
	description := classViewModel descriptionStereotypeContent.
	self assert: (description accessor read: classViewModel) isNil description: 'No stereotype applied initially'.

	description accessor write: 'Clock' to: classViewModel.
	self assert: (description accessor read: classViewModel) equals: 'Clock'.
	self assert: umlClass appliedStereotypes size equals: 1.

	description accessor write: nil to: classViewModel.
	self assert: (description accessor read: classViewModel) isNil description: 'Writing nil must remove applied stereotypes'.
	self assertEmpty: umlClass appliedStereotypes
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testFindOwningPackageAndFindParentViewModelViaOwner [

	| testProject rootPackage otherRootPackage otherClass nestedPackage umlClass umlEnum literal attribute operation association assocEnd packageImport testRegistry rootViewModel emptyViewModel visited |
	testProject := OPProject named: 'OwnerHierarchyProject'.
	rootPackage := OPUMLPackage new name: 'Root'.
	otherRootPackage := OPUMLPackage new name: 'OtherRoot'.
	otherClass := OPUMLClass new name: 'Unrelated'.
	otherRootPackage packagedElements add: otherClass.
	nestedPackage := OPUMLPackage new name: 'Nested'.
	umlClass := OPUMLClass new name: 'Order'.
	umlEnum := OPUMLEnumeration new name: 'Status'.
	literal := OPUMLEnumerationLiteral new
		           name: 'Open';
		           enumeration: umlEnum;
		           yourself.
	attribute := OPUMLProperty new
		             name: 'total';
		             owningClass: umlClass;
		             yourself.
	operation := OPUMLOperation new
		             name: 'submit';
		             owningClass: umlClass;
		             yourself.
	association := OPUMLAssociation new name: 'Rel'.
	assocEnd := OPUMLProperty new
		            name: 'endA';
		            owningAssociation: association;
		            type: umlClass;
		            yourself.
	packageImport := OPUMLPackageImport new
		                 importingNamespace: rootPackage;
		                 importedPackage: nestedPackage;
		                 yourself.
	nestedPackage packagedElements
		add: umlClass;
		add: umlEnum;
		add: association.
	rootPackage packagedElements add: nestedPackage.
	testProject
		addModel: rootPackage;
		addModel: otherRootPackage.
	testRegistry := OPViewModelRegistry forProject: testProject.
	rootViewModel := testRegistry viewModelFor: rootPackage.

	self assert: (rootViewModel findOwningPackageFor: nil) identicalTo: nil.
	self assert: (rootViewModel findOwningPackageFor: rootPackage) identicalTo: nil.
	self assert: (rootViewModel findOwningPackageFor: nestedPackage) identicalTo: rootPackage.
	self assert: (rootViewModel findOwningPackageFor: umlClass) identicalTo: nestedPackage.
	self assert: (rootViewModel findOwningPackageFor: attribute) identicalTo: nestedPackage.
	self assert: (rootViewModel findOwningPackageFor: operation) identicalTo: nestedPackage.
	self assert: (rootViewModel findOwningPackageFor: literal) identicalTo: nestedPackage.
	self assert: (rootViewModel findOwningPackageFor: assocEnd) identicalTo: nestedPackage.

	self assert: rootViewModel findParentViewModel identicalTo: testRegistry projectViewModel.
	self assert: (testRegistry viewModelFor: nestedPackage) findParentViewModel model identicalTo: rootPackage.
	self assert: (testRegistry viewModelFor: umlClass) findParentViewModel model identicalTo: nestedPackage.
	self assert: (testRegistry viewModelFor: attribute) findParentViewModel model identicalTo: umlClass.
	self assert: (testRegistry viewModelFor: operation) findParentViewModel model identicalTo: umlClass.
	self assert: (testRegistry viewModelFor: literal) findParentViewModel model identicalTo: umlEnum.
	self assert: (testRegistry viewModelFor: assocEnd) findParentViewModel model identicalTo: association.
	self assert: (testRegistry viewModelFor: packageImport) findParentViewModel model identicalTo: rootPackage.

	visited := OrderedCollection new.
	(testRegistry viewModelFor: umlClass) allOwnedElementsInModelDo: [ :each | visited add: each ].
	self assertCollection: visited includesAll: {
			rootPackage.
			nestedPackage.
			umlClass.
			association }.
	self denyCollection: visited includesAny: {
			otherRootPackage.
			otherClass }.

	emptyViewModel := OPUmlClassViewModel new.
	visited := OrderedCollection new.
	emptyViewModel allOwnedElementsInModelDo: [ :each | visited add: each ].
	self assertEmpty: visited
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testModelDisplayStringAndModelTypeWithAndWithoutStereotype [

	| umlClass classViewModel plainDisplay stereotypedDisplay modelType |
	umlClass := OPUMLClass new name: 'Alarm'.
	classViewModel := OPUmlClassViewModel new model: umlClass.

	plainDisplay := String streamContents: [ :stream | classViewModel modelDisplayStringOn: stream ].
	self assert: plainDisplay equals: 'Alarm (Class)'.

	umlClass applyStereotype: ClClock new.
	stereotypedDisplay := String streamContents: [ :stream | classViewModel modelDisplayStringOn: stream ].
	self assert: stereotypedDisplay equals: 'Alarm (Clock)'.

	modelType := classViewModel modelType.
	self assert: modelType name equals: 'Class'.
	self assertCollection: (modelType subtypes collect: #name) hasSameElements: #( '«Clock»' )
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testRemoveStereotypesInWhenEmptyAndPopulated [

	| umlClass classViewModel rebuildCount |
	umlClass := OPUMLClass new name: 'Clocked'.
	classViewModel := OPUmlClassViewModel new model: umlClass.
	rebuildCount := 0.
	classViewModel announcer when: OPElementFormNeedsRebuild do: [ rebuildCount := rebuildCount + 1 ] for: self.

	classViewModel removeStereotypesIn: umlClass.
	self assert: rebuildCount equals: 0.

	umlClass applyStereotype: ClClock new.
	classViewModel removeStereotypesIn: umlClass.
	self assertEmpty: umlClass appliedStereotypes.
	self assert: rebuildCount equals: 1
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testStereotypesInForIncludesNestedSubProfilesAndSkipsAbstract [

	| outerProfile innerProfile nonProfilePackage concreteNestedStereotype abstractNestedStereotype umlClass classViewModel matchingStereotypes |
	outerProfile := OPUMLProfile new name: 'OuterProfile'.
	innerProfile := OPUMLProfile new name: 'InnerProfile'.
	nonProfilePackage := OPUMLPackage new name: 'PlainPackage'.
	concreteNestedStereotype := OPUMLStereotype new name: 'NestedClassTag'.
	concreteNestedStereotype ownedAttributes add: (OPUMLProperty new
			 name: 'base_Class';
			 type: (OPUMLXMISpecsStorage metaClassNamed: 'Class');
			 yourself).
	abstractNestedStereotype := OPUMLStereotype new
		                            name: 'AbstractNestedTag';
		                            isAbstract: true;
		                            yourself.
	abstractNestedStereotype ownedAttributes add: (OPUMLProperty new
			 name: 'base_Class';
			 type: (OPUMLXMISpecsStorage metaClassNamed: 'Class');
			 yourself).
	innerProfile packagedElements
		add: concreteNestedStereotype;
		add: abstractNestedStereotype.
	outerProfile packagedElements
		add: innerProfile;
		add: nonProfilePackage.

	umlClass := OPUMLClass new name: 'DomainEntity'.
	classViewModel := OPUmlClassViewModel new model: umlClass.

	matchingStereotypes := classViewModel stereotypesIn: outerProfile for: umlClass.
	self assertCollection: (matchingStereotypes collect: #name) hasSameElements: #( 'NestedClassTag' ).
	self assertEmpty: (OPUmlClassEditorPlugin allStereotypesInProfile: nil)
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testStereotypesInForUsesPassedModelArgument [

	| umlPackage umlClass packageViewModel matchingStereotypes |
	umlPackage := OPUMLPackage new name: 'Root'.
	umlClass := OPUMLClass new name: 'Watch'.
	packageViewModel := OPUmlPackageViewModel new model: umlPackage.

	matchingStereotypes := packageViewModel stereotypesIn: ClClockProfileFactory profile for: umlClass.

	self assert: matchingStereotypes size equals: 1.
	self assert: matchingStereotypes anyOne name equals: 'Clock'
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testUndoAndRedoStereotypeChangePreservesStereotypeAttributeValues [

	| testProject rootPackage otherPackage umlClass projectController undoManager classViewModel form originalClock osVersionBinding posixBinding stereotypeBinding switchedStereotype reviewedBinding stereotypeCommand detachedCommand |
	testProject := OPProject named: 'StereotypeUndoTest'.
	rootPackage := OPUMLPackage new name: 'Root'.
	otherPackage := OPUMLPackage new name: 'Other'.
	rootPackage profileApplications
		add: (OPUMLProfileApplication new
				 appliedProfile: ClClockProfileFactory profile;
				 yourself);
		add: (OPUMLProfileApplication new
				 appliedProfile: IPIssuesProfileFactory profile;
				 yourself).
	umlClass := OPUMLClass new name: 'Timer'.
	originalClock := ClClock new.
	umlClass applyStereotype: originalClock.
	rootPackage packagedElements add: umlClass.
	testProject addModel: rootPackage.

	projectController := OPProjectController forProject: testProject.
	undoManager := projectController undoManager.
	classViewModel := projectController viewModelRegistry viewModelFor: umlClass.
	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: classViewModel.

	osVersionBinding := form bindings detect: [ :each | each description label = 'Os Version' ].
	osVersionBinding presenterValueChanged: 'Linux 6.x'.
	posixBinding := form bindings detect: [ :each | each description label = 'Is Posix Compliant' ].
	posixBinding presenterValueChanged: true.
	self assert: originalClock osVersion equals: 'Linux 6.x'.
	self assert: originalClock posixCompliant description: 'Clock posixCompliant must be true before stereotype change'.

	stereotypeBinding := form bindings detect: [ :each | each description label = 'Stereotype' ].
	stereotypeBinding presenterValueChanged: nil.
	self assertEmpty: umlClass appliedStereotypes.
	stereotypeCommand := undoManager undoStack last.
	self assert: stereotypeCommand class identicalTo: OPUmlChangeStereotypeCommand.
	self assert: (stereotypeCommand affectsRootModel: rootPackage) description: 'Stereotype command must affect its own root model'.
	self
		deny: (stereotypeCommand affectsRootModel: otherPackage)
		description: 'Stereotype command must not affect an unrelated root model'.

	undoManager undo.
	self assert: umlClass appliedStereotypes size equals: 1.
	self assert: umlClass appliedStereotypes first identicalTo: originalClock.
	self assert: umlClass appliedStereotypes first osVersion equals: 'Linux 6.x'.
	self
		assert: umlClass appliedStereotypes first posixCompliant
		description: 'Undoing stereotype removal must preserve prior boolean stereotype attributes'.

	undoManager undo.
	self
		deny: umlClass appliedStereotypes first posixCompliant
		description: 'Undoing earlier stereotype attribute change must update the live restored stereotype'.

	undoManager redo.
	self
		assert: umlClass appliedStereotypes first posixCompliant
		description: 'Redoing stereotype attribute change must update the live stereotype'.

	undoManager redo.
	self assertEmpty: umlClass appliedStereotypes.

	undoManager undo.
	self assert: umlClass appliedStereotypes first identicalTo: originalClock.

	stereotypeBinding := form bindings detect: [ :each | each description label = 'Stereotype' ].
	stereotypeBinding presenterValueChanged: 'IssueTag'.
	switchedStereotype := umlClass appliedStereotypes first.
	self assert: switchedStereotype class identicalTo: IPIssueTag.
	reviewedBinding := form bindings detect: [ :each | each description label = 'Is Reviewed' ].
	reviewedBinding presenterValueChanged: true.
	self assert: switchedStereotype reviewed description: 'Switched IssueTag must record reviewed = true'.

	undoManager undo.
	undoManager undo.
	self assert: umlClass appliedStereotypes first identicalTo: originalClock.
	self assert: originalClock osVersion equals: 'Linux 6.x'.

	undoManager redo.
	self assert: umlClass appliedStereotypes first identicalTo: switchedStereotype.
	undoManager redo.
	self assert: umlClass appliedStereotypes first reviewed description: 'Redoing switched stereotype must restore exact instance'.

	detachedCommand := OPUmlChangeStereotypeCommand
		                   viewModel: OPUmlClassViewModel new
		                   accessor: stereotypeBinding accessor
		                   newValue: nil.
	self
		assert: (detachedCommand affectsRootModel: otherPackage)
		description: 'Detached stereotype command falls back to affectsModel'.
	self assertEmpty: detachedCommand currentAppliedStereotypes.
	detachedCommand restoreStereotypes: #(  )
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testValidateChecksOwnedAttributesOfClassifier [

	| ownerClass association invalidAssociationProperty classViewModel warnings |
	ownerClass := OPUMLClass new name: 'OwnerClass'.
	association := OPUMLAssociation new name: 'Assoc'.
	invalidAssociationProperty := OPUMLProperty new
		                              name: 'untypedEnd';
		                              owningClass: ownerClass;
		                              association: association;
		                              yourself.
	classViewModel := OPUmlClassViewModel new model: ownerClass.
	warnings := OrderedCollection new.

	[ classViewModel validate ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].

	self assert: warnings size equals: 1.
	self
		assert: (warnings first includesSubstring: 'although it is part of')
		description: 'Classifier validation must check ownedAttributes via validateProperty:'
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testValidatePropertyAllFailureBranchesAndRepairs [

	| classA classB dataType interface association endA endB dataTypeProp interfaceProp classViewModel orphanTypedProp orphanUntypedProp warnings |
	classA := OPUMLClass new name: 'ClassA'.
	classB := OPUMLClass new name: 'ClassB'.
	dataType := OPUMLDataType new name: 'Money'.
	interface := OPUMLInterface new name: 'Payable'.
	association := OPUMLAssociation new name: 'Assoc'.
	endA := OPUMLProperty new
		        name: 'endA';
		        owningAssociation: association;
		        yourself.
	endB := OPUMLProperty new
		        name: 'endB';
		        association: association;
		        owningClass: classB;
		        type: classA;
		        yourself.
	dataTypeProp := OPUMLProperty new
		                name: 'amount';
		                datatype: dataType;
		                yourself.
	interfaceProp := OPUMLProperty new
		                 name: 'currency';
		                 interface: interface;
		                 yourself.
	classViewModel := OPUmlClassViewModel new model: classA.
	warnings := OrderedCollection new.

	classViewModel validateProperty: nil.

	[ classViewModel validateProperty: dataTypeProp ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].
	[ classViewModel validateProperty: interfaceProp ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].
	self assertEmpty: warnings.

	[ classViewModel validateProperty: endA ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].
	self assert: endA type identicalTo: classB.

	orphanTypedProp := OPUMLProperty new
		                   name: 'orphanTyped';
		                   type: classA;
		                   yourself.
	[ classViewModel validateProperty: orphanTypedProp ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].
	self assert: orphanTypedProp owningClass identicalTo: classA.

	orphanUntypedProp := OPUMLProperty new
		                     name: 'orphanUntyped';
		                     yourself.
	[ classViewModel validateProperty: orphanUntypedProp ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].
	self assert: orphanUntypedProp owningClass identicalTo: nil.
	self assert: warnings size equals: 3
]

{ #category : 'tests' }
OPUmlElementViewModelTest >> testValidatePropertyWithSingleEndAssociationAndInvalidTypeResumesSafely [

	| association property associationViewModel warningCount |
	association := OPUMLAssociation new name: 'BrokenAssoc'.
	property := OPUMLProperty new
		            name: 'brokenEnd';
		            association: association;
		            owningAssociation: association;
		            yourself.
	association memberEnds add: property.
	associationViewModel := OPUmlAssociationViewModel new model: association.
	warningCount := 0.

	[ associationViewModel validateProperty: property ]
		on: OPModelInvalid
		do: [ :warning |
				warningCount := warningCount + 1.
				warning resume ].

	self assert: warningCount equals: 1.
	self assert: property type isNil description: 'Property type remains nil when no opposite end exists'
]
