"
Tests view model mappings, end multiplicity synchronization, and role labels for UML associations.
"
Class {
	#name : 'OPUmlAssociationViewModelTest',
	#superclass : 'OPAbstractDirectionalRelationshipViewModelTest',
	#category : 'OpenPonk-ClassEditor-Tests-ViewModels',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'ViewModels'
}

{ #category : 'constants' }
OPUmlAssociationViewModelTest >> modelClass [

	^ OPUMLAssociation
]

{ #category : 'initialization' }
OPUmlAssociationViewModelTest >> newRootModel [

	^ OPUMLPackage new
		  name: 'RootPackage';
		  yourself
]

{ #category : 'initialization' }
OPUmlAssociationViewModelTest >> newSourceModel [

	^ OPUMLClass new
		  name: 'ClassA';
		  yourself
]

{ #category : 'initialization' }
OPUmlAssociationViewModelTest >> newTargetModel [

	^ OPUMLClass new
		  name: 'ClassB';
		  yourself
]

{ #category : 'constants' }
OPUmlAssociationViewModelTest >> sourceModelClass [

	^ OPUMLClass
]

{ #category : 'constants' }
OPUmlAssociationViewModelTest >> targetModelClass [

	^ OPUMLClass
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testAttachModelFromToWithUnnamedAssociationTarget [

	| classA classB unnamedAssociation targetAssociationViewModel unnamedSourceClass unnamedSourceViewModel derivationAssociation derivationViewModel |
	classA := OPUMLClass new name: 'ClassA'.
	classB := OPUMLClass new name: 'ClassB'.
	unnamedAssociation := OPUMLAssociation new.
	unnamedAssociation memberEnds
		add: (OPUMLProperty new
				 owningAssociation: unnamedAssociation;
				 name: 'classA';
				 type: classA);
		add: (OPUMLProperty new
				 owningAssociation: unnamedAssociation;
				 name: 'classB';
				 type: classB).
	unnamedSourceClass := OPUMLClass new.
	rootModel packagedElements
		add: classA;
		add: classB;
		add: unnamedAssociation;
		add: unnamedSourceClass.
	targetAssociationViewModel := registry viewModelFor: unnamedAssociation.
	unnamedSourceViewModel := registry viewModelFor: unnamedSourceClass.

	derivationAssociation := OPUMLAssociation new.
	derivationViewModel := OPUmlAssociationViewModel new
		                       model: derivationAssociation;
		                       registry: registry;
		                       yourself.
	derivationViewModel attachModelFrom: unnamedSourceViewModel to: targetAssociationViewModel.

	self assert: derivationAssociation memberEnds size equals: 2.
	self assert: derivationAssociation memberEnds first type identicalTo: unnamedSourceClass.
	self assert: derivationAssociation memberEnds first name equals: ''.
	self assert: derivationAssociation memberEnds second type identicalTo: unnamedAssociation.
	self assert: derivationAssociation memberEnds second name equals: ''
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testCanSwitchSourceAndTargetAndDescriptionActionWhenIncomplete [

	| incompleteAssociation incompleteViewModel |
	incompleteAssociation := OPUMLAssociation new.
	incompleteViewModel := OPUmlAssociationViewModel new model: incompleteAssociation.

	self
		deny: incompleteViewModel canSwitchSourceAndTarget
		description: 'Association with fewer than 2 ends cannot switch source and target'.
	self
		assert: incompleteViewModel descriptionActionSwitchSourceTarget isNil
		description: 'Action description must be nil when source and target cannot be switched'.
	incompleteViewModel switchSourceAndTarget.
	self assertEmpty: incompleteAssociation memberEnds
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testCreationPriorityIsHigherThanClassifierPriority [

	| classifierViewModel associationViewModel |
	classifierViewModel := OPUmlClassifierViewModel new.
	associationViewModel := OPUmlAssociationViewModel new.
	self assert: classifierViewModel creationPriority equals: 10.
	self assert: associationViewModel creationPriority equals: 20.
	self
		assert: classifierViewModel creationPriority < associationViewModel creationPriority
		description:
		'Classifier creation priority must be strictly lower than association priority to ensure nodes render before edges during Redo'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testCreationPriorityIsHigherWhenReferencingAssociation [

	| relatorClass derivationAssociation derivationViewModel |
	relatorClass := OPUMLClass new name: 'Relator'.
	derivationAssociation := OPUMLAssociation new name: 'derivation'.
	OPUMLProperty new
		owningAssociation: derivationAssociation;
		name: 'relator';
		type: relatorClass.
	OPUMLProperty new
		owningAssociation: derivationAssociation;
		name: 'material';
		type: model.
	derivationAssociation memberEnds addAll: derivationAssociation ownedEnds.
	rootModel packagedElements
		add: relatorClass;
		add: derivationAssociation.
	derivationViewModel := registry viewModelFor: derivationAssociation.

	self assert: viewModel creationPriority equals: 20.
	self assert: derivationViewModel creationPriority equals: 30.
	self
		assert: derivationViewModel creationPriority > viewModel creationPriority
		description: 'Association targeting another association must have strictly higher creationPriority'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testDependentElementsIncludesAssociationsReferencingSelf [

	| relatorClass derivationAssociation |
	relatorClass := OPUMLClass new name: 'Relator'.
	derivationAssociation := OPUMLAssociation new name: 'derivation'.
	OPUMLProperty new
		owningAssociation: derivationAssociation;
		name: 'relator';
		type: relatorClass.
	OPUMLProperty new
		owningAssociation: derivationAssociation;
		name: 'material';
		type: model.
	rootModel packagedElements
		add: relatorClass;
		add: derivationAssociation.

	self assertCollection: viewModel dependentElements includesAll: { derivationAssociation }.
	self denyCollection: viewModel dependentElements includesAny: { model }
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testDependentElementsPreservesMemberEndAndReferencingAssociationOrder [

	| packageModel classA classB mainAssociation end1 end2 referencingAssociations testProject testProjectController associationViewModel dependents |
	packageModel := OPUMLPackage new
		                name: 'Pkg';
		                yourself.
	classA := OPUMLClass new
		          name: 'A';
		          yourself.
	classB := OPUMLClass new
		          name: 'B';
		          yourself.
	end1 := OPUMLProperty new
		        name: 'endA';
		        type: classB;
		        owningClass: classA;
		        yourself.
	end2 := OPUMLProperty new
		        name: 'endB';
		        type: classA;
		        owningClass: classB;
		        yourself.
	mainAssociation := OPUMLAssociation new
		                   name: 'MainAssoc';
		                   yourself.
	mainAssociation memberEnds
		add: end1;
		add: end2.
	packageModel packagedElements
		add: classA;
		add: classB;
		add: mainAssociation.

	referencingAssociations := (1 to: 4) collect: [ :eachIndex |
			                           | refAssoc refEnd1 refEnd2 |
			                           refAssoc := OPUMLAssociation new
				                                       name: 'Ref' , eachIndex asString;
				                                       yourself.
			                           refEnd1 := OPUMLProperty new
				                                      type: mainAssociation;
				                                      yourself.
			                           refEnd2 := OPUMLProperty new
				                                      type: classA;
				                                      yourself.
			                           refAssoc ownedEnds
				                           add: refEnd1;
				                           add: refEnd2.
			                           refAssoc memberEnds
				                           add: refEnd1;
				                           add: refEnd2.
			                           packageModel packagedElements add: refAssoc.
			                           refAssoc ].

	testProject := OPProject named: 'UmlAssocOrderTest'.
	testProject addModel: packageModel.
	testProjectController := OPProjectController forProject: testProject.
	associationViewModel := testProjectController viewModelRegistry viewModelFor: mainAssociation.

	dependents := associationViewModel dependentElements.
	self assert: dependents isSequenceable description: 'Association dependentElements must be sequenceable'.
	self assert: dependents asArray equals: {
			end1.
			end2 } , referencingAssociations
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testDescriptionIsNavigableWriteUpdatesNavigability [
	"Verifies that descriptionIsNavigable writes navigability directly to the view model without calling #viewModel."

	| descriptions desc targetEnd |
	descriptions := OPUmlPropertyMagritteDescriptions
		                reader: [ :aViewModel | aViewModel model memberEnds second ]
		                labelPrefix: 'Target: '.
	desc := descriptions descriptionIsNavigable.
	desc accessor write: true to: viewModel.
	targetEnd := model memberEnds second.
	self assert: targetEnd isNavigable description: 'Target association end must become navigable after write: true'.
	self assert: targetEnd owningClass identicalTo: sourceModel
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testModelDisplayStringWithNilTypes [

	| untypedAssociation untypedViewModel displayString |
	untypedAssociation := OPUMLAssociation new name: 'links'.
	untypedAssociation memberEnds
		add: OPUMLProperty new;
		add: OPUMLProperty new.
	untypedViewModel := OPUmlAssociationViewModel new model: untypedAssociation.

	displayString := String streamContents: [ :stream | untypedViewModel modelDisplayStringOn: stream ].
	self assert: displayString equals: 'links [? -> ?] (Association)'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testModelDisplayStringWithUnnamedTypes [

	| unnamedAssociation unnamedViewModel displayString |
	unnamedAssociation := OPUMLAssociation new.
	unnamedAssociation memberEnds
		add: (OPUMLProperty new
				 type: OPUMLClass new;
				 yourself);
		add: (OPUMLProperty new
				 type: OPUMLClass new;
				 yourself).
	unnamedViewModel := OPUmlAssociationViewModel new model: unnamedAssociation.

	displayString := String streamContents: [ :stream | unnamedViewModel modelDisplayStringOn: stream ].
	self assert: displayString equals: '[? -> ?] (Association)'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testModelTargetReturnsNilWhenFewerThanTwoEnds [

	| singleEndAssociation singleEndViewModel |
	singleEndAssociation := OPUMLAssociation new.
	singleEndAssociation memberEnds add: (OPUMLProperty new
			 type: sourceModel;
			 yourself).
	singleEndViewModel := OPUmlAssociationViewModel new model: singleEndAssociation.

	self assert: singleEndViewModel modelTarget isNil description: 'Association with one end must return nil target'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testSwitchSourceAndTargetActionIsUndoableAndRedoable [

	| otherPackage projectController undoManager form switchButton firstEnd secondEnd switchCommand |
	otherPackage := OPUMLPackage new name: 'Other'.
	projectController := OPProjectController forProject: project.
	undoManager := projectController undoManager.
	viewModel := projectController viewModelRegistry viewModelFor: model.
	firstEnd := model memberEnds first.
	secondEnd := model memberEnds second.

	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: viewModel.

	switchButton := form components detect: [ :each |
		                (each isKindOf: SpButtonPresenter) and: [ each label = 'Switch source/target' ] ].
	switchButton click.

	self assert: model memberEnds first identicalTo: secondEnd.
	self assert: model memberEnds second identicalTo: firstEnd.
	self assert: undoManager canUndo description: 'Switching association source and target must be recorded in undoManager'.
	switchCommand := undoManager undoStack first.
	self assert: (switchCommand affectsRootModel: rootModel) description: 'Switch command must affect its own root model'.
	self deny: (switchCommand affectsRootModel: otherPackage) description: 'Switch command must not affect an unrelated root model'.

	undoManager undo.
	self assert: model memberEnds first identicalTo: firstEnd.
	self assert: model memberEnds second identicalTo: secondEnd.

	undoManager redo.
	self assert: model memberEnds first identicalTo: secondEnd.
	self assert: model memberEnds second identicalTo: firstEnd
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testSwitchSourceAndTargetPreservesOwnedEndsAndOwningAssociation [

	| firstEnd secondEnd |
	firstEnd := model memberEnds first.
	secondEnd := model memberEnds second.
	self assert: firstEnd owningAssociation identicalTo: model.
	self assert: secondEnd owningAssociation identicalTo: model.

	viewModel switchSourceAndTarget.

	self assert: model memberEnds first identicalTo: secondEnd.
	self assert: model memberEnds second identicalTo: firstEnd.
	self assert: firstEnd owningAssociation identicalTo: model.
	self assert: secondEnd owningAssociation identicalTo: model.
	self assertCollection: model ownedEnds hasSameElements: {
			firstEnd.
			secondEnd }
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testSwitchSourceAndTargetSwapsEndsAndAnnouncesEvents [

	| firstEnd secondEnd thirdEnd swappedCount rebuildCount actionDescription detachedCommand |
	firstEnd := model memberEnds first.
	secondEnd := model memberEnds second.
	thirdEnd := OPUMLProperty new
		            name: 'third';
		            yourself.
	model memberEnds add: thirdEnd.
	swappedCount := 0.
	rebuildCount := 0.
	viewModel announcer when: OPAssociationEndsSwapped do: [ swappedCount := swappedCount + 1 ] for: self.
	viewModel announcer when: OPElementFormNeedsRebuild do: [ rebuildCount := rebuildCount + 1 ] for: self.

	actionDescription := viewModel descriptionActionSwitchSourceTarget.
	actionDescription action value: nil.

	self assert: model memberEnds first identicalTo: secondEnd.
	self assert: model memberEnds second identicalTo: firstEnd.
	self assert: (model memberEnds at: 3) identicalTo: thirdEnd.
	self assert: swappedCount equals: 1.
	self assert: rebuildCount equals: 1.

	detachedCommand := OPUmlSwitchAssociationEndsCommand viewModel: (OPUmlAssociationViewModel new model: model).
	self assert: (detachedCommand affectsRootModel: rootModel) description: 'Detached switch command falls back to affectsModel'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testUndoDeletionOfConnectedClassifierPreservesNavigableAssociationEndOrder [

	| testProject rootPackage classA classB association sourceEnd targetEnd projectController associationViewModel undoManager |
	testProject := OPProject named: 'ClassifierDeleteAssocOrderTest'.
	rootPackage := OPUMLPackage new
		               name: 'Root';
		               yourself.
	classA := OPUMLClass new
		          name: 'ClassA';
		          yourself.
	classB := OPUMLClass new
		          name: 'ClassB';
		          yourself.
	association := OPUMLAssociation new
		               name: 'link';
		               yourself.
	sourceEnd := OPUMLProperty new
		             name: 'sourceEnd';
		             type: classA;
		             owningAssociation: association;
		             yourself.
	targetEnd := OPUMLProperty new
		             name: 'targetEnd';
		             type: classB;
		             owningAssociation: association;
		             yourself.
	rootPackage packagedElements
		add: classA;
		add: classB;
		add: association.
	testProject addModel: rootPackage.
	projectController := OPProjectController forProject: testProject.
	associationViewModel := projectController viewModelRegistry viewModelFor: association.
	undoManager := projectController undoManager.

	associationViewModel writeNavigability: true to: sourceEnd.
	undoManager inTransaction: [
		undoManager execute: (OPRemoveModelElementCommand model: classA projectController: projectController) ].
	undoManager undo.
	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' ).

	undoManager inTransaction: [
		undoManager execute: (OPRemoveModelElementCommand model: classB projectController: projectController) ].
	undoManager undo.
	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' ).

	associationViewModel writeNavigability: true to: targetEnd.
	undoManager inTransaction: [
		undoManager execute: (OPRemoveModelElementCommand model: association projectController: projectController) ].
	undoManager undo.
	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' ).

	associationViewModel writeNavigability: false to: sourceEnd.
	undoManager inTransaction: [
		undoManager execute: (OPRemoveModelElementCommand model: association projectController: projectController) ].
	undoManager undo.
	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' )
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testUndoDeletionOfSourceNavigableAssociationPreservesMemberEndsOrderAndDirection [

	| testProject rootPackage classA classB association sourceEnd targetEnd diagram projectController diagramController associationViewModel undoManager associationShape |
	testProject := OPProject named: 'SourceNavigableUndoTest'.
	rootPackage := OPUMLPackage new
		               name: 'Root';
		               yourself.
	classA := OPUMLClass new
		          name: 'ClassA';
		          yourself.
	classB := OPUMLClass new
		          name: 'ClassB';
		          yourself.
	association := OPUMLAssociation new
		               name: 'link';
		               yourself.
	sourceEnd := OPUMLProperty new
		             name: 'sourceEnd';
		             type: classA;
		             owningAssociation: association;
		             yourself.
	targetEnd := OPUMLProperty new
		             name: 'targetEnd';
		             type: classB;
		             owningAssociation: association;
		             yourself.
	rootPackage packagedElements
		add: classA;
		add: classB;
		add: association.
	testProject addModel: rootPackage.
	diagram := OPOpenPonkDiagram forModelElement: rootPackage.
	testProject addDiagram: diagram.
	projectController := OPProjectController forProject: testProject.
	associationViewModel := projectController viewModelRegistry viewModelFor: association.
	associationViewModel writeNavigability: true to: sourceEnd.

	diagramController := OPUmlPackageDiagramController new.
	diagramController projectController: projectController.
	diagramController model: rootPackage.
	diagramController diagramElement: diagram.
	diagramController canvasPresenter: OPHeadlessCanvasPresenter new.
	projectController controllers add: diagramController.
	diagramController showAllElements.

	undoManager := projectController undoManager.
	diagramController removeModelElement: association.
	undoManager undo.

	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' ).
	self assert: associationViewModel modelSource identicalTo: classA.
	self assert: associationViewModel modelTarget identicalTo: classB.
	self assert: sourceEnd owningClass identicalTo: classB.
	self assert: targetEnd owningAssociation identicalTo: association.
	associationShape := diagram ownedElements detect: [ :each | each modelElement == association ].
	self
		assert: associationShape tailMarker isNotNil
		description: 'Source-navigable arrow must remain on tail (source) end after undo'.
	self assert: associationShape headMarker isNil description: 'Non-navigable target end must have no head marker after undo'.

	undoManager redo.
	self denyCollection: rootPackage packagedElements includesAny: { association }.
	undoManager undo.
	self assert: (association memberEnds collect: #name as: Array) equals: #( 'sourceEnd' 'targetEnd' ).
	self assert: associationViewModel modelSource identicalTo: classA.
	self assert: associationViewModel modelTarget identicalTo: classB
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testValidateAndValidateMemberEndCount [

	| invalidAssociation invalidViewModel warnings |
	invalidAssociation := OPUMLAssociation new name: 'InvalidAssoc'.
	OPUMLProperty new
		name: 'onlyEnd';
		type: sourceModel;
		owningAssociation: invalidAssociation.
	invalidViewModel := OPUmlAssociationViewModel new model: invalidAssociation.
	warnings := OrderedCollection new.

	[ invalidViewModel validate ]
		on: OPModelInvalid
		do: [ :warning |
				warnings add: warning messageText.
				warning resume ].

	self assert: warnings size equals: 1.
	self
		assert: (warnings anySatisfy: [ :text | text includesSubstring: 'memberEnds instead of 2' ])
		description: 'Validation must report invalid memberEnd count'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testWriteMultiplicityFromTo [

	| property |
	property := OPUMLProperty new.

	viewModel writeMultiplicityFrom: '1' to: property.
	self assert: property lowerValue value equals: 1.
	self assert: property upperValue value equals: 1.

	viewModel writeMultiplicityFrom: '*' to: property.
	self assert: property lowerValue value equals: 0.
	self assert: property upperValue value equals: '*'.

	viewModel writeMultiplicityFrom: '2..5' to: property.
	self assert: property lowerValue value equals: 2.
	self assert: property upperValue value equals: 5.

	viewModel writeMultiplicityFrom: '1..*' to: property.
	self assert: property lowerValue value equals: 1.
	self assert: property upperValue value equals: '*'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testWriteMultiplicityReplacesWrongLiteralTypesForXmiRoundtrip [

	| umlPackage umlClass property xmiString reloadedPackage reloadedClass reloadedProperty |
	umlPackage := OPUMLPackage new name: 'MultiplicityTest'.
	umlClass := OPUMLClass new name: 'Person'.
	property := OPUMLProperty new
		            name: 'items';
		            lowerValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		            upperValue: (OPUMLLiteralInteger new value: 1);
		            yourself.
	umlClass ownedAttributes add: property.
	umlPackage packagedElements add: umlClass.

	viewModel writeMultiplicityFrom: '0..*' to: property.

	self assert: property lowerValue class identicalTo: OPUMLLiteralInteger.
	self assert: property lowerValue value equals: 0.
	self assert: property upperValue class identicalTo: OPUMLLiteralUnlimitedNatural.
	self assert: property upperValue value equals: '*'.

	xmiString := OPUMLXMIWriter toString: umlPackage.
	reloadedPackage := OPUMLXMIReader readFrom: xmiString readStream.
	reloadedClass := reloadedPackage packagedElements detect: [ :each | each isKindOf: OPUMLClass ].
	reloadedProperty := reloadedClass ownedAttributes first.
	self assert: reloadedProperty lowerValue class identicalTo: OPUMLLiteralInteger.
	self assert: reloadedProperty lowerValue value equals: 0.
	self assert: reloadedProperty upperValue class identicalTo: OPUMLLiteralUnlimitedNatural.
	self assert: reloadedProperty upperValue value equals: '*'
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testWriteMultiplicityTrimsWhitespaceAndRejectsInvalidInput [

	| property |
	property := OPUMLProperty new.
	viewModel writeMultiplicityFrom: ' 1..* ' to: property.
	self assert: property lowerValue value equals: 1.
	self assert: property lowerValue value class identicalTo: SmallInteger.
	self assert: property upperValue value equals: '*'.

	viewModel writeMultiplicityFrom: ' 2 .. 5 ' to: property.
	self assert: property lowerValue value equals: 2.
	self assert: property upperValue value equals: 5.
	self assert: property upperValue value class identicalTo: SmallInteger.

	{ nil. ''. '   '. 'abc'. '0..'. '..1'. '*..*'. '2..1'. '-1..2'. '1.5'. '1..2..3' } do: [ :eachInvalid |
			self
				should: [ viewModel writeMultiplicityFrom: eachInvalid to: property ]
				raise: MAValidationError
				description: 'Invalid multiplicity string must raise MAValidationError'.
			self assert: property lowerValue value equals: 2.
			self assert: property upperValue value equals: 5 ]
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testWriteNavigabilityPreservesMemberEndsOrderAndOwnership [

	| firstEnd secondEnd |
	firstEnd := model memberEnds first.
	secondEnd := model memberEnds second.

	viewModel writeNavigability: true to: firstEnd.
	self assert: model memberEnds first identicalTo: firstEnd.
	self assert: model memberEnds second identicalTo: secondEnd.
	self assert: firstEnd association identicalTo: model.
	self assert: firstEnd owningClass identicalTo: targetModel.
	self assert: firstEnd owningAssociation identicalTo: nil.
	self assert: firstEnd owner identicalTo: targetModel.
	self denyCollection: model ownedEnds includesAny: { firstEnd }.
	self assertCollection: targetModel ownedAttributes includesAll: { firstEnd }.

	viewModel writeNavigability: false to: firstEnd.
	self assert: model memberEnds first identicalTo: firstEnd.
	self assert: model memberEnds second identicalTo: secondEnd.
	self assert: firstEnd association identicalTo: model.
	self assert: firstEnd owningClass identicalTo: nil.
	self assert: firstEnd owningAssociation identicalTo: model.
	self assert: firstEnd owner identicalTo: model.
	self assertCollection: model ownedEnds includesAll: { firstEnd }.
	self denyCollection: targetModel ownedAttributes includesAny: { firstEnd }
]

{ #category : 'tests' }
OPUmlAssociationViewModelTest >> testWriteNavigabilityWithNonClassOppositeTypeUsesNavigableOwnedEnds [

	| relatorClass derivationAssociation relatorEnd materialEnd derivationViewModel |
	relatorClass := OPUMLClass new name: 'Relator'.
	derivationAssociation := OPUMLAssociation new name: 'derivation'.
	relatorEnd := OPUMLProperty new
		              owningAssociation: derivationAssociation;
		              name: 'relator';
		              type: relatorClass.
	materialEnd := OPUMLProperty new
		               owningAssociation: derivationAssociation;
		               name: 'material';
		               type: model.
	rootModel packagedElements
		add: relatorClass;
		add: derivationAssociation.
	derivationViewModel := registry viewModelFor: derivationAssociation.

	derivationViewModel writeNavigability: true to: relatorEnd.
	self
		assert: relatorEnd isNavigable
		description: 'End whose opposite is an Association must become navigable via navigableOwnedEnds'.
	self assert: relatorEnd owningClass identicalTo: nil.
	self assert: relatorEnd owningAssociation identicalTo: derivationAssociation.
	self assertCollection: derivationAssociation navigableOwnedEnds includesAll: { relatorEnd }.

	derivationViewModel writeNavigability: false to: relatorEnd.
	self deny: relatorEnd isNavigable description: 'Disabling navigability must remove end from navigableOwnedEnds'.
	self assert: relatorEnd owningClass identicalTo: nil.
	self assert: relatorEnd owningAssociation identicalTo: derivationAssociation.
	self denyCollection: derivationAssociation navigableOwnedEnds includesAny: { relatorEnd }
]

{ #category : 'constants' }
OPUmlAssociationViewModelTest >> viewModelClass [

	^ OPUmlAssociationViewModel
]
