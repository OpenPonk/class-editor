"
A bounded shape representing a UML Package, rendered as a tabbed folder container that manages nested elements and hidden package visualizations.
"
Class {
	#name : 'OPUmlPackageShape',
	#superclass : 'OPBoundNode',
	#traits : 'OPTColoredAsFill + OPTUmlPackageableShape',
	#classTraits : 'OPTColoredAsFill classTrait + OPTUmlPackageableShape classTrait',
	#instVars : [
		'nameLabel',
		'stereotypeLabel',
		'ear',
		'hiddenPackages'
	],
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'layout' }
OPUmlPackageShape >> adaptBoundsToInnerBounds: anInnerRectangle [
	"Resizes package shape to safely encompass direct children and centers it with ear/header offset."
	| requiredWidth requiredHeight |
	requiredWidth := (anInnerRectangle width + 80) max: 240.
	requiredHeight := (anInnerRectangle height + 90) max: 120.
	self roassalShape extent: requiredWidth @ requiredHeight.
	self roassalShape translateTo: anInnerRectangle center x @ (anInnerRectangle center y - 20)
]

{ #category : 'interactions' }
OPUmlPackageShape >> addSelectionDraggableInteraction [
	roassalShape @ (OPRSSelectionDraggable thatAlsoDragsShapesProvidedByBlock: [ self innerDraggableRoassalShapes ])
]

{ #category : 'accessing' }
OPUmlPackageShape >> attachedShapes [

	^ super attachedShapes , {
		  nameLabel.
		  stereotypeLabel.
		  ear }
]

{ #category : 'testing' }
OPUmlPackageShape >> isContainer [
	^ true
]

{ #category : 'creating - subelements' }
OPUmlPackageShape >> minHeight [
	^ 60
]

{ #category : 'creating - subelements' }
OPUmlPackageShape >> minWidth [
	^ 120
]

{ #category : 'accessing' }
OPUmlPackageShape >> nameText [

	^ String streamContents: [ :stream |
		  self hiddenPackages do: [ :each |
			  stream << each name asString << '::' ].
		  stream
		  << ((self modelElement name ifNil: [ ' ' ]) ifEmpty: [ ' ' ]) ]
]

{ #category : 'creating - subelements' }
OPUmlPackageShape >> padding [
	^ 40
]

{ #category : 'actions' }
OPUmlPackageShape >> pushBack [

	roassalShape ifNil: [ ^ self ].
	stereotypeLabel pushBack.
	nameLabel pushBack.
	roassalShape pushBack.
	ear pushBack
]

{ #category : 'actions' }
OPUmlPackageShape >> pushFront [

	roassalShape ifNil: [ ^ self ].

	ear pushFront.
	roassalShape pushFront.
	nameLabel pushFront.
	stereotypeLabel pushFront
]

{ #category : 'removing' }
OPUmlPackageShape >> removeRender [

	super removeRender.
	nameLabel := nil.
	stereotypeLabel := nil.
	ear := nil
]

{ #category : 'rendering' }
OPUmlPackageShape >> renderBasicShape [

	^ RSBox new
		  width: self minWidth * 2;
		  height: self minHeight * 2;
		  color: self renderedFillColor;
		  borderColor: self diagramTheme inkColor;
		  yourself
]

{ #category : 'rendering' }
OPUmlPackageShape >> renderShapeDetails [

	ear := RSBox new
		       width: 35;
		       height: 15;
		       color: self renderedFillColor;
		       borderColor: self diagramTheme inkColor;
		       model: self;
		       yourself.
	self canvas add: ear.
	nameLabel := RSLabel new
		             color: self diagramTheme textColor;
		             model: self;
		             yourself.
	stereotypeLabel := RSLabel new
		                   height: nameLabel height - 2;
		                   color: self diagramTheme textColor;
		                   model: self;
		                   yourself.
	self canvas add: nameLabel.
	self canvas add: stereotypeLabel.
	RSLocation new
		insideCornerLeft;
		offset: 0 @ self roassalShape border width;
		stick: ear on: self roassalShape.
	RSLocation new
		inner;
		top;
		stick: stereotypeLabel on: self roassalShape.
	RSLocation new
		outer;
		below;
		stick: nameLabel on: stereotypeLabel.
	nameLabel
		when: RSExtentChangedEvent
		do: [ :event |
				self roassalShape width: {
						self width.
						self minWidth.
						(nameLabel width + self padding) } max ]
		for: self
]

{ #category : 'interactions' }
OPUmlPackageShape >> selectableInteraction [

	^ OPRSSelectable
]

{ #category : 'interactions' }
OPUmlPackageShape >> shouldBeResizableByUser [

	^ true
]

{ #category : 'accessing' }
OPUmlPackageShape >> stereotypeText [

	^ (self modelElement oclIsKindOf: #Profile)
		  ifTrue: [ '«profile»' ]
		  ifFalse: [ '' ]
]

{ #category : 'rendering' }
OPUmlPackageShape >> updateRenderFromModel [

	nameLabel text: self nameText.
	stereotypeLabel text: self stereotypeText.

	super updateRenderFromModel.

	roassalShape signalUpdate
]

{ #category : 'initialization' }
OPUmlPackageShape >> updateRoassalShapeColorFromStyles [

	| renderedFill inkColor textColor |
	renderedFill := self renderedFillColor.
	inkColor := self diagramTheme inkColor.
	textColor := self diagramTheme textColor.
	self roassalShape
		color: renderedFill;
		borderColor: inkColor.
	ear
		color: renderedFill;
		borderColor: inkColor.
	nameLabel color: textColor.
	stereotypeLabel color: textColor
]
