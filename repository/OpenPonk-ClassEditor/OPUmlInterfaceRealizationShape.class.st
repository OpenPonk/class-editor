"
Diagram edge shape for a UML InterfaceRealization, rendered as a dashed line ending in a hollow triangle.
"
Class {
	#name : 'OPUmlInterfaceRealizationShape',
	#superclass : 'OPUmlEdge',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'Roassal2 - accessing' }
OPUmlInterfaceRealizationShape >> headMarker [

	^ OPRSEmptyMarkerBuilder triangle
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationShape >> minimumExportVersion [

	^ 3
]

{ #category : 'rendering' }
OPUmlInterfaceRealizationShape >> renderBasicShape [

	^ super renderBasicShape
		  dashed;
		  yourself
]

{ #category : 'rendering' }
OPUmlInterfaceRealizationShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	super updateRenderFromTheme.
	self roassalShape
		dashed;
		signalUpdate
]
