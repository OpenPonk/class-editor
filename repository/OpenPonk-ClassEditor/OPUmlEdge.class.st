"
An abstract base edge shape for UML relationships, managing stroke styles, colors, and line markers according to model semantics.
"
Class {
	#name : 'OPUmlEdge',
	#superclass : 'OPEdge',
	#traits : 'OPTColoredAsStroke',
	#classTraits : 'OPTColoredAsStroke classTrait',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPUmlEdge >> colorMarker: aMarker [

	aMarker ifNotNil: [ :theMarker |
		aMarker shape color: (self roassalShape ifNil: [ Color black ] ifNotNil: [ :theShape | theShape color ]) ].
	^ aMarker
]

{ #category : 'Roassal2 - accessing' }
OPUmlEdge >> headMarker [

	^ nil
]

{ #category : 'private' }
OPUmlEdge >> rebindRoassalEndpoints [

	self roassalShape
		from: RSBox new;
		to: RSBox new.
	self removeEndpointAnchors.
	self roassalShape
		from: self sourceRoassalShape;
		to: self targetRoassalShape;
		update
]

{ #category : 'rendering' }
OPUmlEdge >> renderBasicShape [

	^ OPRSPolyline new
		  attachPoint: OPRSOrthogonalBorderAttachPoint new;
		  controlPointsController: OPRSDraggableCPController new;
		  addInteraction: OPRSDraggableControlPoints;
		  color: Color black;
		  from: self sourceRoassalShape;
		  to: self targetRoassalShape;
		  markerStart: (self colorMarker: self tailMarker);
		  markerEnd: (self colorMarker: self headMarker);
		  yourself
]

{ #category : 'Roassal2 - manipulation' }
OPUmlEdge >> switchSourceAndTarget [

	| originalSource originalSourceBalance |
	originalSource := self source.
	self source: self target.
	self target: originalSource.
	originalSourceBalance := self sourceAnchorBalance.
	self sourceAnchorBalance: self targetAnchorBalance.
	self targetAnchorBalance: originalSourceBalance.
	self isRendered ifFalse: [ ^ self ].
	(self roassalShape propertyAt: OPRSDraggableControlPoints ifAbsent: [ nil ])
		ifNotNil: [ :controlPointsInteraction | controlPointsInteraction updateDuring: [ self rebindRoassalEndpoints ] ]
		ifNil: [ self rebindRoassalEndpoints ]
]

{ #category : 'Roassal2 - accessing' }
OPUmlEdge >> tailMarker [

	^ nil
]

{ #category : 'rendering' }
OPUmlEdge >> updateRenderFromModel [

	super updateRenderFromModel.

	self roassalShape
		resetMarkers;
		markerEnd: (self colorMarker: self headMarker);
		markerStart: (self colorMarker: self tailMarker).

	self roassalShape signalUpdate
]
