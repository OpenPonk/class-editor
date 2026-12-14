"
Tests rendering, <<interface>> keyword label, upright name, compartments, and minimum export version of OPUmlInterfaceShape.
"
Class {
	#name : 'OPUmlInterfaceShapeTest',
	#superclass : 'OPAbstractUmlCompartmentableShapeTest',
	#category : 'OpenPonk-ClassEditor-Tests-DiagramElements',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'instance creation' }
OPUmlInterfaceShapeTest >> modelClass [

	^ OPUMLInterface
]

{ #category : 'hooks' }
OPUmlInterfaceShapeTest >> shapeClass [

	^ OPUmlInterfaceShape
]

{ #category : 'tests' }
OPUmlInterfaceShapeTest >> testInterfaceKeywordLabelAndAppliedStereotype [

	| labels labelTexts appliedStereo |
	model name: 'Printable'.
	shape modelElement: model.
	shape renderIn: canvas.

	labels := canvas deepShapes select: #isLabel.
	labelTexts := labels collect: #text.
	self assertCollection: labelTexts hasSameElements: #( '«interface»' 'Printable' ).
	self assert: (labels detect: [ :each | each text = 'Printable' ]) emphasis equals: TextEmphasis normal.
	self assert: shape minimumExportVersion equals: 3.
	self assert: shape attributesCompartment identicalTo: nil.
	self assert: shape operationsCompartment identicalTo: nil.

	appliedStereo := OPUMLStereotype new.
	model appliedStereotypes add: appliedStereo.
	shape modelChanged.
	labelTexts := canvas deepShapes select: #isLabel thenCollect: #text.
	self assertCollection: labelTexts hasSameElements: #( '«interface, Stereotype»' 'Printable' )
]

{ #category : 'tests' }
OPUmlInterfaceShapeTest >> testInterfaceKeywordNotDuplicatedOnReRender [

	| initialStereoLabel |
	model name: 'Closable'.
	shape modelElement: model.
	shape renderIn: canvas.
	initialStereoLabel := shape stereotypeLabel.
	self assert: initialStereoLabel class equals: OPUmlCompartmentableLabel.

	shape removeRender.
	canvas := RSCanvas new.
	shape renderIn: canvas.
	self assert: shape stereotypeLabel identicalTo: initialStereoLabel
]
