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
			OPRSTheme
				use: self diagramTheme
				during: [
				theMarker shape color: (self roassalShape ifNil: [ self renderedStrokeColor ] ifNotNil: [ :theShape | theShape color ]) ] ].
	^ aMarker
]

{ #category : 'Roassal2 - accessing' }
OPUmlEdge >> headMarker [

	^ nil
]

{ #category : 'private' }
OPUmlEdge >> invertAttachedEdgeAnchorBalances [

	| rootDiagram |
	self isRendered ifTrue: [
		(OPRSEdgeEndpointAnchor attachedAnchorsOn: self roassalShape) do: [ :eachAnchor | eachAnchor balance: 1 - eachAnchor balance ] ].
	rootDiagram := self.
	[ rootDiagram owningElement exists ] whileTrue: [ rootDiagram := rootDiagram owningElement ].
	rootDiagram allOwnedElements do: [ :eachElement |
			eachElement isEdge ifTrue: [
					eachElement source == self ifTrue: [
						eachElement sourceAnchorBalance ifNotNil: [ :balance | eachElement sourceAnchorBalance: 1 - balance ] ].
					eachElement target == self ifTrue: [
						eachElement targetAnchorBalance ifNotNil: [ :balance | eachElement targetAnchorBalance: 1 - balance ] ] ] ]
]

{ #category : 'private' }
OPUmlEdge >> rebindRoassalEndpointsWithInnerWaypoints: aPointCollection [

	self roassalShape
		from: RSBox new;
		to: RSBox new.
	self removeEndpointAnchors.
	self roassalShape
		from: self sourceRoassalShape;
		to: self targetRoassalShape.
	aPointCollection ifNotEmpty: [ self roassalShape innerControlPoints: aPointCollection ].
	self roassalShape update
]

{ #category : 'rendering' }
OPUmlEdge >> renderBasicShape [

	^ OPRSTheme use: self diagramTheme during: [
			  OPRSPolyline new
				  attachPoint: OPRSOrthogonalBorderAttachPoint new;
				  controlPointsController: OPRSDraggableCPController new;
				  addInteraction: OPRSDraggableControlPoints;
				  color: self renderedStrokeColor;
				  from: self sourceRoassalShape;
				  to: self targetRoassalShape;
				  markerStart: (self colorMarker: self tailMarker);
				  markerEnd: (self colorMarker: self headMarker);
				  yourself ]
]

{ #category : 'Roassal2 - manipulation' }
OPUmlEdge >> switchSourceAndTarget [

	| originalSource originalSourceBalance reversedInnerWaypoints |
	originalSource := self source.
	self source: self target.
	self target: originalSource.
	originalSourceBalance := self sourceAnchorBalance.
	self sourceAnchorBalance: self targetAnchorBalance.
	self targetAnchorBalance: originalSourceBalance.
	self isRendered ifFalse: [
			waypoints ifNotNil: [ waypoints := waypoints reversed ].
			self invertAttachedEdgeAnchorBalances.
			^ self ].
	reversedInnerWaypoints := self roassalShape innerControlPoints reversed.
	(self roassalShape propertyAt: OPRSDraggableControlPoints ifAbsent: [ nil ])
		ifNotNil: [ :controlPointsInteraction |
			controlPointsInteraction updateDuring: [ self rebindRoassalEndpointsWithInnerWaypoints: reversedInnerWaypoints ] ]
		ifNil: [ self rebindRoassalEndpointsWithInnerWaypoints: reversedInnerWaypoints ].
	self waypoints: self roassalShape controlPoints copy.
	self invertAttachedEdgeAnchorBalances
]

{ #category : 'Roassal2 - accessing' }
OPUmlEdge >> tailMarker [

	^ nil
]

{ #category : 'rendering' }
OPUmlEdge >> updateMarkers [

	OPRSTheme use: self diagramTheme during: [
			self roassalShape
				resetMarkers;
				markerEnd: (self colorMarker: self headMarker);
				markerStart: (self colorMarker: self tailMarker) ]
]

{ #category : 'rendering' }
OPUmlEdge >> updateOwnRenderFromTheme [

	super updateOwnRenderFromTheme.
	self updateMarkers
]

{ #category : 'rendering' }
OPUmlEdge >> updateRenderFromModel [

	super updateRenderFromModel.
	self updateMarkers.
	self roassalShape signalUpdate
]

{ #category : 'initialization' }
OPUmlEdge >> updateRoassalShapeColorFromStyles [

	OPRSTheme use: self diagramTheme during: [ self roassalShape color: self renderedColor ]
]
