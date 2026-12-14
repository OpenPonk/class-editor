"
Tests dashed line rendering, hollow triangle head marker, theme refresh preservation, and minimum export version of OPUmlInterfaceRealizationShape.
"
Class {
	#name : 'OPUmlInterfaceRealizationShapeTest',
	#superclass : 'OPAbstractUmlEdgeTest',
	#category : 'OpenPonk-ClassEditor-Tests-DiagramElements',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'instance creation' }
OPUmlInterfaceRealizationShapeTest >> modelClass [

	^ OPUMLInterfaceRealization
]

{ #category : 'hooks' }
OPUmlInterfaceRealizationShapeTest >> shapeClass [

	^ OPUmlInterfaceRealizationShape
]

{ #category : 'tests' }
OPUmlInterfaceRealizationShapeTest >> testDashedLineHollowTriangleAndThemePreservation [

	shape modelElement: model.
	shape updateRenderFromTheme.
	self deny: shape isRendered description: 'Theme refresh on unrendered shape must remain unrendered'.

	shape source renderIn: canvas.
	shape target renderIn: canvas.
	shape renderIn: canvas.

	self assert: shape minimumExportVersion equals: 3.
	self assert: shape roassalShape border dashArray equals: #( 4 ).
	self assert: shape roassalShape markerEnd class equals: OPRSEmptyMarker.

	OPDiagramTheme use: OPDiagramTheme dark during: [ shape updateRenderFromTheme ].
	self assert: shape roassalShape border dashArray equals: #( 4 ).
	self assert: shape roassalShape markerEnd class equals: OPRSEmptyMarker
]
