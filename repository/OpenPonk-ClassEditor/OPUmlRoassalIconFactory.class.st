"
Builds crisp vector Roassal composite icons for UML canvas elements and selection adornments, using native geometric primitives so they render cleanly on screen and in PNG, SVG, and PDF exports across light and dark themes.
"
Class {
	#name : 'OPUmlRoassalIconFactory',
	#superclass : 'Object',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'building - common' }
OPUmlRoassalIconFactory class >> adornmentBorderWidth: aNumber [

	^ RSBorder new
		  color: self adornmentStrokeColor;
		  width: aNumber;
		  capRound;
		  joinRound;
		  yourself
]

{ #category : 'building - common' }
OPUmlRoassalIconFactory class >> adornmentStrokeColor [

	^ Color fromHexString: '2B8FD6'
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> attributeAdornmentIcon [

	| border legs crossbar |
	border := self adornmentBorderWidth: 1.8.
	legs := RSPolyline new
		        controlPoints: {
				        (-4.2 @ 5.2).
				        (0 @ -5.2).
				        (4.2 @ 5.2) };
		        border: border;
		        yourself.
	crossbar := RSLine new
		            startPoint: -2.6 @ 1.6;
		            endPoint: 2.6 @ 1.6;
		            border: border;
		            yourself.
	^ self
		  compositeWith: {
				  legs.
				  crossbar }
		  extent: 16 @ 16
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> commentBubbleFillColor: aFillColor borderColor: aBorderColor [

	| bubbleBorder lineBorder bubble topLine bottomLine composite |
	bubbleBorder := RSBorder new
		                color: aBorderColor;
		                width: 1.1;
		                joinRound;
		                yourself.
	lineBorder := RSBorder new
		              color: aBorderColor;
		              width: 1.1;
		              capRound;
		              yourself.
	bubble := RSPolygon new
		          points: {
				          (-4.5 @ -6.0).
				          (4.5 @ -6.0).
				          (6.5 @ -4.0).
				          (6.5 @ 0.8).
				          (4.5 @ 2.8).
				          (2.2 @ 2.8).
				          (4.0 @ 6.0).
				          (-0.5 @ 2.8).
				          (-4.5 @ 2.8).
				          (-6.5 @ 0.8).
				          (-6.5 @ -4.0).
				          (-4.5 @ -6.0) };
		          color: aFillColor;
		          border: bubbleBorder;
		          yourself.
	topLine := RSLine new
		           startPoint: -3.4 @ -3.0;
		           endPoint: 3.4 @ -3.0;
		           border: lineBorder;
		           yourself.
	bottomLine := RSLine new
		              startPoint: -3.4 @ -0.4;
		              endPoint: 1.8 @ -0.4;
		              border: lineBorder;
		              yourself.
	composite := self
		             compositeWith: {
				             bubble.
				             topLine.
				             bottomLine }
		             extent: 16 @ 16.
	composite
		propertyAt: #commentBubble put: bubble;
		propertyAt: #commentLines put: {
				topLine.
				bottomLine }.
	^ composite
]

{ #category : 'building - common' }
OPUmlRoassalIconFactory class >> compositeWith: aShapeCollection extent: anExtentPoint [

	| composite boundingBox |
	composite := RSComposite new.
	boundingBox := RSBox new
		               extent: anExtentPoint;
		               color: Color transparent;
		               border: nil;
		               yourself.
	composite
		add: boundingBox;
		addAll: aShapeCollection;
		adjustToChildren.
	^ composite
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> directedAssociationAdornmentIcon [

	| border stem arrowHead |
	border := self adornmentBorderWidth: 1.6.
	stem := RSPolyline new
		        controlPoints: {
				        (-5.5 @ 5.2).
				        (2.4 @ 5.2).
				        (2.4 @ -5.0) };
		        border: border;
		        yourself.
	arrowHead := RSPolyline new
		             controlPoints: {
				             (-1.4 @ -1.2).
				             (2.4 @ -5.2).
				             (6.2 @ -1.2) };
		             border: border;
		             yourself.
	^ self
		  compositeWith: {
				  stem.
				  arrowHead }
		  extent: 16 @ 16
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> generalizationAdornmentIcon [

	| stemBorder triangleBorder stem triangle |
	stemBorder := self adornmentBorderWidth: 1.6.
	triangleBorder := self adornmentBorderWidth: 1.5.
	stem := RSPolyline new
		        controlPoints: {
				        (-5.5 @ 5.2).
				        (2.4 @ 5.2).
				        (2.4 @ 0.2) };
		        border: stemBorder;
		        yourself.
	triangle := RSPolygon new
		            points: {
				            (2.4 @ -5.6).
				            (-1.8 @ 0.2).
				            (6.6 @ 0.2).
				            (2.4 @ -5.6) };
		            noPaint;
		            border: triangleBorder;
		            yourself.
	^ self
		  compositeWith: {
				  stem.
				  triangle }
		  extent: 16 @ 16
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> literalAdornmentIcon [

	| letter |
	letter := RSPolyline new
		          controlPoints: {
				          (-3.2 @ -5.2).
				          (-3.2 @ 5.0).
				          (3.6 @ 5.0) };
		          border: (self adornmentBorderWidth: 1.8);
		          yourself.
	^ self compositeWith: { letter } extent: 16 @ 16
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> operationAdornmentIcon [

	| letter |
	letter := RSEllipse new
		          extent: 8.4 @ 10.4;
		          noPaint;
		          border: (self adornmentBorderWidth: 1.8);
		          yourself.
	^ self compositeWith: { letter } extent: 16 @ 16
]

{ #category : 'building - icons' }
OPUmlRoassalIconFactory class >> updateCommentBubble: aComposite fillColor: aFillColor borderColor: aBorderColor [

	aComposite propertyAt: #commentBubble ifPresent: [ :bubble |
			bubble
				color: aFillColor;
				borderColor: aBorderColor ].
	aComposite propertyAt: #commentLines ifPresent: [ :lines | lines do: [ :eachLine | eachLine borderColor: aBorderColor ] ]
]
