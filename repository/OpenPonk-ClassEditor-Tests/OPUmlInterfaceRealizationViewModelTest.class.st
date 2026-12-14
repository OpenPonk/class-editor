"
Tests ViewModel contracts, ownership, removal, display strings, and Magritte descriptions for UML interface realizations.
"
Class {
	#name : 'OPUmlInterfaceRealizationViewModelTest',
	#superclass : 'OPAbstractDirectionalRelationshipViewModelTest',
	#category : 'OpenPonk-ClassEditor-Tests-ViewModels',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'ViewModels'
}

{ #category : 'constants' }
OPUmlInterfaceRealizationViewModelTest >> modelClass [

	^ OPUMLInterfaceRealization
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationViewModelTest >> newRootModel [

	^ OPUMLPackage new
		  name: 'RootPackage';
		  yourself
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationViewModelTest >> newSourceModel [

	^ OPUMLClass new
		  name: 'Document';
		  yourself
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationViewModelTest >> newTargetModel [

	^ OPUMLInterface new
		  name: 'Printable';
		  yourself
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationViewModelTest >> setUpParentModel [

	^ sourceModel
]

{ #category : 'constants' }
OPUmlInterfaceRealizationViewModelTest >> sourceModelClass [

	^ OPUMLClass
]

{ #category : 'constants' }
OPUmlInterfaceRealizationViewModelTest >> targetModelClass [

	^ OPUMLInterface
]

{ #category : 'tests' }
OPUmlInterfaceRealizationViewModelTest >> testBasicRemoveModelClearsContractAndImplementingClassifier [

	viewModel removeModel.

	self assertEmpty: sourceModel interfaceRealizations.
	self assert: model contract identicalTo: nil.
	self assert: model implementingClassifier identicalTo: nil.

	"Calling basicRemoveModel again when already detached must be idempotent"
	viewModel basicRemoveModel.
	self assert: model contract identicalTo: nil.
	self assert: model implementingClassifier identicalTo: nil.

	"Removing when implementingClassifier does not contain the realization must handle absent entry cleanly"
	model instVarNamed: #implementingClassifier put: sourceModel.
	viewModel basicRemoveModel.
	self assert: model implementingClassifier identicalTo: nil
]

{ #category : 'tests' }
OPUmlInterfaceRealizationViewModelTest >> testDescriptionsAndMetadata [

	self assert: viewModel creationPriority equals: 20.
	self assert: viewModel icon equals: OPUmlIcons interfaceRealizationIcon.
	self assert: viewModel descriptionName identicalTo: nil.
	self assert: viewModel descriptionVisibility identicalTo: nil.
	self assert: (viewModel descriptionImplementingClassifier accessor read: viewModel) equals: 'Document'.
	self assert: (viewModel descriptionContract accessor read: viewModel) equals: 'Printable'.
	self
		deny: (viewModel descriptionImplementingClassifier accessor canWrite: viewModel)
		description: 'Implementing Classifier field must be read-only'.
	self deny: (viewModel descriptionContract accessor canWrite: viewModel) description: 'Contract field must be read-only'
]

{ #category : 'tests' }
OPUmlInterfaceRealizationViewModelTest >> testDescriptionsReturnEmptyStringWhenEndpointsNil [

	| emptyRealization emptyViewModel |
	emptyRealization := OPUMLInterfaceRealization new.
	emptyViewModel := OPUmlInterfaceRealizationViewModel new
		                  model: emptyRealization;
		                  yourself.

	self assert: (emptyViewModel descriptionImplementingClassifier accessor read: emptyViewModel) equals: ''.
	self assert: (emptyViewModel descriptionContract accessor read: emptyViewModel) equals: ''
]

{ #category : 'tests' }
OPUmlInterfaceRealizationViewModelTest >> testModelDisplayStringWithNamedAndNilEndpoints [

	| displayString emptyRealization emptyViewModel emptyDisplayString |
	displayString := String streamContents: [ :stream | viewModel modelDisplayStringOn: stream ].
	self assert: displayString equals: 'Document => Printable (InterfaceRealization)'.

	emptyRealization := OPUMLInterfaceRealization new.
	emptyViewModel := OPUmlInterfaceRealizationViewModel new
		                  model: emptyRealization;
		                  yourself.
	emptyDisplayString := String streamContents: [ :stream | emptyViewModel modelDisplayStringOn: stream ].
	self assert: emptyDisplayString equals: '? => ? (InterfaceRealization)'
]

{ #category : 'tests' }
OPUmlInterfaceRealizationViewModelTest >> testRegisterModelInRestoresAndRejectsInvalidParent [

	| invalidPackage invalidInterface |
	viewModel removeModel.
	self assertEmpty: sourceModel interfaceRealizations.

	viewModel registerModelIn: sourceModel.
	self assertCollection: sourceModel interfaceRealizations hasSameElements: { model }.
	self assert: model implementingClassifier identicalTo: sourceModel.

	invalidPackage := OPUMLPackage new name: 'Pkg'.
	invalidInterface := OPUMLInterface new name: 'OtherInterface'.
	self should: [ viewModel registerModelIn: invalidPackage ] raise: AssertionFailure.
	self should: [ viewModel registerModelIn: invalidInterface ] raise: AssertionFailure
]

{ #category : 'constants' }
OPUmlInterfaceRealizationViewModelTest >> viewModelClass [

	^ OPUmlInterfaceRealizationViewModel
]
