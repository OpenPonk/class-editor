"
A visual component representing a comment icon embedded within a compartment or attached to a classifier shape.
"
Class {
	#name : 'OPUmlCommentIcon',
	#superclass : 'OPUmlCompartmentableContent',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'rendering' }
OPUmlCommentIcon >> bottomPadding [

	^ 2
]

{ #category : 'rendering' }
OPUmlCommentIcon >> defaultBorderColor [

	^ Color fromHexString: '54A3CB'
]

{ #category : 'rendering' }
OPUmlCommentIcon >> defaultFillColor [

	^ Color fromHexString: 'B4D6E9'
]

{ #category : 'rendering' }
OPUmlCommentIcon >> extentToFitContents [

	^ self extent
	  + (self rightPadding @ (self topPadding + self bottomPadding))
]

{ #category : 'rendering' }
OPUmlCommentIcon >> renderBasicShape [

	^ OPUmlRoassalIconFactory
		  commentBubbleFillColor: (self diagramTheme adaptFillColor: self defaultFillColor)
		  borderColor: (self diagramTheme adaptStrokeColor: self defaultBorderColor)
]

{ #category : 'rendering' }
OPUmlCommentIcon >> rightPadding [

	^ 5
]

{ #category : 'rendering' }
OPUmlCommentIcon >> topPadding [

	^ 2
]

{ #category : 'rendering' }
OPUmlCommentIcon >> updateOwnRenderFromStyles [

	OPUmlRoassalIconFactory
		updateCommentBubble: self roassalShape
		fillColor: (self diagramTheme adaptFillColor: self defaultFillColor)
		borderColor: (self diagramTheme adaptStrokeColor: self defaultBorderColor).
	self roassalShape signalUpdate
]

{ #category : 'geometry' }
OPUmlCommentIcon >> xCoordinateForOwner [

	^ self owningElement encompassingRectangle right - (self width / 2)
	  - self rightPadding
]
