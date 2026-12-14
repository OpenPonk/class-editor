"
Tests ViewModel contracts, form descriptions, operation validation, type completion, and dependency discovery for UML interfaces.
"
Class {
	#name : 'OPUmlInterfaceViewModelTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ClassEditor-Tests-ViewModels',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPUmlInterfaceViewModelTest >> testChildrenModelsAndDependentElements [

	| package interface superInterface implementingClass attribute operation generalization realization project projectController registry interfaceViewModel classViewModel |
	package := OPUMLPackage new name: 'Root'.
	interface := OPUMLInterface new name: 'Printable'.
	superInterface := OPUMLInterface new name: 'Serializable'.
	implementingClass := OPUMLClass new name: 'Document'.
	attribute := OPUMLProperty new name: 'format'.
	operation := OPUMLOperation new name: 'print'.
	interface ownedAttributes add: attribute.
	interface ownedOperations add: operation.
	generalization := OPUMLGeneralization new
		                  specific: interface;
		                  general: superInterface;
		                  yourself.
	interface generalizations add: generalization.
	realization := OPUMLInterfaceRealization new
		               implementingClassifier: implementingClass;
		               contract: interface;
		               yourself.
	package packagedElements
		add: interface;
		add: superInterface;
		add: implementingClass.

	project := OPProject named: 'InterfaceViewModelTest'.
	project addModel: package.
	projectController := OPProjectController forProject: project.
	registry := projectController viewModelRegistry.
	interfaceViewModel := registry viewModelFor: interface.
	classViewModel := registry viewModelFor: implementingClass.

	self assert: interfaceViewModel class equals: OPUmlInterfaceViewModel.
	self assert: interfaceViewModel icon equals: OPUmlIcons interfaceIcon.
	self assertCollection: interfaceViewModel childrenModels hasSameElements: {
			attribute.
			operation.
			generalization }.
	self assertCollection: classViewModel childrenModels includesAll: { realization }.
	self assertCollection: interfaceViewModel dependentElements includesAll: {
			generalization.
			realization }.
	self assertCollection: classViewModel dependentElements includesAll: { realization }
]

{ #category : 'tests' }
OPUmlInterfaceViewModelTest >> testCreateModelInPackageAndDescriptions [

	| package project projectController registry interfaceViewModel createdInterface labels |
	package := OPUMLPackage new name: 'Root'.
	project := OPProject named: 'InterfaceCreateTest'.
	project addModel: package.
	projectController := OPProjectController forProject: project.
	registry := projectController viewModelRegistry.

	interfaceViewModel := OPUmlInterfaceViewModel new
		                      registry: registry;
		                      yourself.
	createdInterface := interfaceViewModel createModelIn: package.

	self assert: createdInterface class equals: OPUMLInterface.
	self assert: createdInterface name equals: 'Interface'.
	self assertCollection: package packagedElements includesAll: { createdInterface }.
	labels := interfaceViewModel magritteDescription children collect: #label.
	self assertCollection: labels includesAll: #( 'Name' 'Visibility' 'Comment' ).
	self denyCollection: labels includesAny: #( 'Is Abstract' )
]

{ #category : 'tests' }
OPUmlInterfaceViewModelTest >> testOperationValidationOnInterfaceAndEstablishedTypeNames [

	| package interface implementingClass operation property project projectController registry operationViewModel propertyViewModel detachedOperationViewModel |
	package := OPUMLPackage new name: 'Root'.
	interface := OPUMLInterface new name: 'Comparable'.
	implementingClass := OPUMLClass new name: 'Order'.
	operation := OPUMLOperation new name: 'compareTo'.
	interface ownedOperations add: operation.
	property := OPUMLProperty new name: 'comparator'.
	implementingClass ownedAttributes add: property.
	package packagedElements
		add: interface;
		add: implementingClass.

	project := OPProject named: 'InterfaceOperationTest'.
	project addModel: package.
	projectController := OPProjectController forProject: project.
	registry := projectController viewModelRegistry.

	operationViewModel := registry viewModelFor: operation.
	operationViewModel validate.
	self assert: operationViewModel model interface identicalTo: interface.

	detachedOperationViewModel := OPUmlOperationViewModel new
		                              model: (OPUMLOperation new name: 'orphan');
		                              yourself.
	self should: [ detachedOperationViewModel validate ] raise: OPModelInvalid.

	propertyViewModel := registry viewModelFor: property.
	self assertCollection: propertyViewModel establishedTypeNames includesAll: #( 'Comparable' 'Order' ).
	self assert: (propertyViewModel typeNamed: 'Comparable') identicalTo: interface
]
