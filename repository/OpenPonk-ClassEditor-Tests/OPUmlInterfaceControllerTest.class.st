"
Tests OPUmlInterfaceController creation, package containment, strict relationship connectivity, hover adornments, and attribute/operation rendering.
"
Class {
	#name : 'OPUmlInterfaceControllerTest',
	#superclass : 'OPUmlClassifierControllerTest',
	#category : 'OpenPonk-ClassEditor-Tests-Controllers',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPUmlInterfaceControllerTest class >> diagramElementClass [

	^ OPUmlInterfaceShape
]

{ #category : 'constants' }
OPUmlInterfaceControllerTest >> controllerClass [

	^ OPUmlInterfaceController
]

{ #category : 'constants' }
OPUmlInterfaceControllerTest >> modelClass [

	^ OPUMLInterface
]

{ #category : 'tests' }
OPUmlInterfaceControllerTest >> testAdornmentsCreateOperationAssociationAndGeneralization [

	| mockWorkbench mockForm editor palette targetInterfaceController selectable adornmentBoxes focusCalls |
	controller createModelIn: diagramController model.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.

	targetInterfaceController := OPUmlInterfaceController new.
	targetInterfaceController diagramController: diagramController.
	targetInterfaceController createModelIn: diagramController model.
	diagramController addController: targetInterfaceController.
	targetInterfaceController
		createDiagramElement;
		renderDiagramElement.

	focusCalls := 0.
	mockForm := Mock new.
	mockForm stub focusFirstInput will: [ focusCalls := focusCalls + 1 ].
	mockWorkbench := Mock new.
	(mockWorkbench stub openFormOn: Any) willReturn: nil.
	mockWorkbench stub form willReturn: mockForm.
	mockWorkbench stub projectController willReturn: diagramController projectController.
	editor := (OPEditor on: OPUmlClassEditorPlugin new)
		          workbench: mockWorkbench;
		          yourself.
	palette := editor palette.
	diagramController editor: editor.
	palette createPaletteFor: diagramController.

	selectable := controller roassalShape propertyAt: OPRSSelectable.
	selectable fakeClicked: controller roassalShape.
	adornmentBoxes := diagramController canvas shapes select: [ :eachShape |
		                  eachShape class == RSBox and: [ eachShape model == controller roassalShape ] ].
	self assert: adornmentBoxes size equals: 3.

	adornmentBoxes first announce: RSMouseLeftClick new.
	self assert: controller model ownedOperations size equals: 1.
	self assert: focusCalls equals: 1.

	adornmentBoxes second announce: RSMouseLeftClick new.
	self assert: palette selectedTool class identicalTo: OPConnectionCreationTool.
	palette selectedTool selectedControllers: { targetInterfaceController }.
	self assert: (diagramController model packagedElements count: [ :each | each isKindOf: OPUMLAssociation ]) equals: 1.

	adornmentBoxes third announce: RSMouseLeftClick new.
	self assert: palette selectedTool class identicalTo: OPConnectionCreationTool.
	palette selectedTool selectedControllers: { targetInterfaceController }.
	self assert: controller model generalizations size equals: 1
]

{ #category : 'tests' }
OPUmlInterfaceControllerTest >> testPackageAndDiagramCanContainInterface [

	| packageController |
	packageController := OPUmlPackageController new.
	self assert: (diagramController canBeTargetFor: controller) description: 'Diagram must accept Interface'.
	self assert: (packageController canBeTargetFor: controller) description: 'Package must accept Interface'
]

{ #category : 'tests' }
OPUmlInterfaceControllerTest >> testShowInterfaceWithAttributeAndOperationInDiagram [

	| attribute operation renderedModels |
	attribute := OPUMLProperty new name: 'maxSize'.
	operation := OPUMLOperation new name: 'execute'.
	model ownedAttributes add: attribute.
	model ownedOperations add: operation.
	diagramController showInDiagramModel: model.
	renderedModels := diagramController canvas nodes
		                  select: [ :each | each model isNotNil ]
		                  thenCollect: [ :each | each model modelElement ].
	self assertCollection: renderedModels includesAll: {
			attribute.
			operation }.
	self assert: (diagramController hasControllerForModel: attribute) description: 'Attribute controller must be registered'.
	self assert: (diagramController hasControllerForModel: operation) description: 'Operation controller must be registered'
]

{ #category : 'tests' }
OPUmlInterfaceControllerTest >> testStrictConnectivityRules [

	| otherInterfaceController classController realizationController associationController generalizationFromInterface generalizationFromClass |
	otherInterfaceController := OPUmlInterfaceController new.
	classController := OPUmlClassController new.
	realizationController := OPUmlInterfaceRealizationController new.
	associationController := OPUmlAssociationController new.

	self assert: (controller canBeSourceFor: associationController) description: 'Interface must be source for Association'.
	self assert: (controller canBeTargetFor: associationController) description: 'Interface must be target for Association'.
	self assert: (controller canBeTargetFor: OPUmlAttributeController new) description: 'Interface must accept Attribute'.
	self assert: (controller canBeTargetFor: OPUmlOperationController new) description: 'Interface must accept Operation'.

	self assert: (classController canBeSourceFor: realizationController) description: 'Class must be source for InterfaceRealization'.
	self
		deny: (controller canBeSourceFor: realizationController)
		description: 'Interface must not be source for InterfaceRealization'.
	self assert: (controller canBeTargetFor: realizationController) description: 'Interface must be target for InterfaceRealization'.
	self
		deny: (classController canBeTargetFor: realizationController)
		description: 'Class must not be target for InterfaceRealization'.

	generalizationFromInterface := OPUmlGeneralizationController new
		                               source: controller;
		                               yourself.
	generalizationFromClass := OPUmlGeneralizationController new
		                           source: classController;
		                           yourself.
	self assert: (controller canBeSourceFor: generalizationFromInterface) description: 'Interface must be source for Generalization'.
	self
		assert: (otherInterfaceController canBeTargetFor: generalizationFromInterface)
		description: 'Interface must generalize Interface'.
	self deny: (controller canBeTargetFor: generalizationFromInterface) description: 'Interface must not generalize itself'.
	self deny: (classController canBeTargetFor: generalizationFromInterface) description: 'Interface must not generalize Class'.
	self deny: (controller canBeTargetFor: generalizationFromClass) description: 'Class must not generalize Interface'
]
