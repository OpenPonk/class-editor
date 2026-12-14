"
Tests OPUmlInterfaceRealizationController creation, ownership, cascading removal, and undo/redo behavior.
"
Class {
	#name : 'OPUmlInterfaceRealizationControllerTest',
	#superclass : 'OPUmlRelationshipControllerTest',
	#category : 'OpenPonk-ClassEditor-Tests-Controllers',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPUmlInterfaceRealizationControllerTest class >> diagramElementClass [

	^ OPUmlInterfaceRealizationShape
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationControllerTest >> assignModelSource [

	model implementingClassifier: sourceModel
]

{ #category : 'initialization' }
OPUmlInterfaceRealizationControllerTest >> assignModelTarget [

	model contract: targetModel
]

{ #category : 'constants' }
OPUmlInterfaceRealizationControllerTest >> controllerClass [

	^ OPUmlInterfaceRealizationController
]

{ #category : 'constants' }
OPUmlInterfaceRealizationControllerTest >> modelClass [

	^ OPUMLInterfaceRealization
]

{ #category : 'constants' }
OPUmlInterfaceRealizationControllerTest >> targetControllerClass [

	^ OPUmlInterfaceController
]

{ #category : 'constants' }
OPUmlInterfaceRealizationControllerTest >> targetModelClass [

	^ OPUMLInterface
]

{ #category : 'tests - creation' }
OPUmlInterfaceRealizationControllerTest >> testCanClassBeTarget [

	self
		deny: (OPUmlClassController new canBeTargetFor: controller)
		description: 'Class controller must not be target for InterfaceRealization'.
	self
		assert: (OPUmlInterfaceController new canBeTargetFor: controller)
		description: 'Interface controller must be target for InterfaceRealization'
]

{ #category : 'tests' }
OPUmlInterfaceRealizationControllerTest >> testCreateModelInAndParentModelInTarget [

	| firstController secondController detachedController |
	self prepareToShow.
	firstController := OPUmlInterfaceRealizationController new
		                   diagramController: diagramController;
		                   source: self sourceController;
		                   target: self targetController;
		                   yourself.
	firstController createModelIn: sourceModel.
	self assert: firstController model implementingClassifier identicalTo: sourceModel.
	self assert: firstController model contract identicalTo: targetModel.

	secondController := OPUmlInterfaceRealizationController new
		                    diagramController: diagramController;
		                    source: self sourceController;
		                    target: self targetController;
		                    yourself.
	secondController createModelIn: diagramController model.
	self assert: secondController model implementingClassifier identicalTo: sourceModel.

	controller source: nil.
	self assert: (controller parentModelInTarget: self targetController) identicalTo: sourceModel.
	detachedController := OPUmlInterfaceRealizationController new.
	self assert: (detachedController parentModelInTarget: self targetController) identicalTo: nil
]

{ #category : 'tests' }
OPUmlInterfaceRealizationControllerTest >> testDescriptionName [

	self prepareToShow.
	self assert: controller viewModel descriptionName identicalTo: nil
]

{ #category : 'tests' }
OPUmlInterfaceRealizationControllerTest >> testRemovingInterfaceCascadesRealizationRemovalAndUndoRestores [

	| undoManager |
	self showInDiagram.
	undoManager := diagramController undoManager.
	self assert: (diagramController hasControllerForModel: model) description: 'Realization controller must exist before removal'.
	self assertCollection: sourceModel interfaceRealizations includesAll: { model }.

	diagramController removeModelElement: targetModel.

	self denyCollection: sourceModel interfaceRealizations includesAny: { model }.
	self
		deny: (diagramController hasControllerForModel: model)
		description: 'Realization controller must be removed when interface is deleted'.

	undoManager undo.
	self assertCollection: sourceModel interfaceRealizations includesAll: { model }.
	self assert: (diagramController hasControllerForModel: model) description: 'Undo must restore realization controller'.
	self assert: model contract identicalTo: targetModel.
	self assert: model implementingClassifier identicalTo: sourceModel
]
