"
Verifies light and dark diagram theme adaptation, live theme switching, export theme overrides, vector canvas icons, and canonical style persistence across UML class editor shapes and adornments.
"
Class {
	#name : 'OPUmlThemeTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ClassEditor-Tests-DiagramElements',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'helpers' }
OPUmlThemeTest >> newDiagramOn: aCanvas [

	^ OPOpenPonkDiagram new
		  canvas: aCanvas;
		  yourself
]

{ #category : 'helpers' }
OPUmlThemeTest >> newStereotypeNamed: aSymbol [

	| stereotypeClass |
	stereotypeClass := Object newAnonymousSubclass.
	stereotypeClass addSlot: #umlClassName => InstanceVariableSlot.
	stereotypeClass compile: 'umlClassName ^ umlClassName' classified: 'accessing'.
	stereotypeClass compile: 'umlClassName: aName umlClassName := aName' classified: 'accessing'.
	stereotypeClass compile: 'umlMetaClass ^ OPUMLClass new' classified: 'accessing'.
	^ stereotypeClass new
		  umlClassName: aSymbol;
		  yourself
]

{ #category : 'tests' }
OPUmlThemeTest >> testClassAndEnumerationAdornmentsUseVectorShapesWithoutBitmaps [

	| rootModel project projectController diagramController classController enumController classSelectable enumSelectable classIcons enumIcons |
	rootModel := OPUMLPackage new name: 'Root'.
	project := OPProject new.
	project addModel: rootModel.
	projectController := OPProjectController forProject: project.
	diagramController := OPUmlPackageDiagramController new.
	diagramController canvasPresenter: (OPHeadlessCanvasPresenter new
			 canvas: RSCanvas new;
			 yourself).
	diagramController diagramElement: (OPOpenPonkDiagram forModelElement: rootModel).
	projectController addDiagramController: diagramController.
	diagramController model: rootModel.

	classController := OPUmlClassController new.
	classController diagramController: diagramController.
	classController createModelIn: rootModel.
	diagramController addController: classController.
	classController
		createDiagramElement;
		renderDiagramElement.

	enumController := OPUmlEnumerationController new.
	enumController diagramController: diagramController.
	enumController createModelIn: rootModel.
	diagramController addController: enumController.
	enumController
		createDiagramElement;
		renderDiagramElement.

	classSelectable := classController roassalShape propertyAt: OPRSSelectable.
	classSelectable fakeClicked: classController roassalShape.
	classIcons := diagramController canvas shapes select: [ :each |
		              each class == RSComposite and: [ each model == classController roassalShape ] ].
	self assert: classIcons size equals: 3.
	classIcons do: [ :eachIcon | self assert: eachIcon extent equals: 16 @ 16 ].
	self assertEmpty: (diagramController canvas deepShapes select: [ :each | each isKindOf: RSBitmap ]).

	enumSelectable := enumController roassalShape propertyAt: OPRSSelectable.
	enumSelectable fakeClicked: enumController roassalShape.
	enumIcons := diagramController canvas shapes select: [ :each |
		             each class == RSComposite and: [ each model == enumController roassalShape ] ].
	self assert: enumIcons size equals: 1.
	self assert: enumIcons anyOne extent equals: 16 @ 16.
	self assertEmpty: (diagramController canvas deepShapes select: [ :each | each isKindOf: RSBitmap ])
]

{ #category : 'tests' }
OPUmlThemeTest >> testClassShapeSeparatorsUpdateAcrossThemesAndPreserveCanonicalSton [

	| canvas diagram umlClass attribute classShape attributeLabel compartmentableShape roundtripped |
	canvas := RSCanvas new.
	diagram := self newDiagramOn: canvas.
	umlClass := OPUMLClass new name: 'Account'.
	attribute := OPUMLProperty new name: 'balance'.
	umlClass ownedAttributes add: attribute.
	classShape := OPUmlClassShape in: diagram forModelElement: umlClass.
	attributeLabel := OPUmlAttributeLabel new
		                  modelElement: attribute;
		                  yourself.
	classShape addAttribute: attributeLabel.

	OPDiagramTheme use: OPDiagramTheme light during: [
			classShape renderIn: canvas.
			attributeLabel renderIn: canvas.
			self assert: classShape roassalShape color equals: OPDiagramTheme light surfaceColor.
			self assert: classShape roassalShape borderColor equals: OPDiagramTheme light inkColor.
			self denyEmpty: classShape separators.
			classShape separators do: [ :eachSeparator | self assert: eachSeparator color equals: OPDiagramTheme light inkColor ] ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			diagram updateRenderFromTheme.
			self assert: classShape roassalShape color equals: OPDiagramTheme dark surfaceColor.
			self assert: classShape roassalShape borderColor equals: OPDiagramTheme dark inkColor.
			classShape separators do: [ :eachSeparator | self assert: eachSeparator color equals: OPDiagramTheme dark inkColor ].
			self assert: attributeLabel roassalShape color equals: OPDiagramTheme dark textColor.

			classShape strokeColor: Color red.
			classShape updateRenderFromStyles.
			classShape separators do: [ :eachSeparator | self assert: eachSeparator color equals: classShape renderedBorderColor ].
			self assert: classShape fillColor equals: Color white.
			self assert: classShape strokeColor equals: Color red ].

	roundtripped := STON fromString: (STON toString: classShape).
	roundtripped modelElement: umlClass.
	self assert: roundtripped fillColor equals: Color white.
	self assert: roundtripped strokeColor equals: Color red.

	compartmentableShape := OPUmlCompartmentableShape in: diagram.
	OPDiagramTheme
		use: OPDiagramTheme dark
		during: [ self assert: compartmentableShape separatorColor equals: OPDiagramTheme dark inkColor ]
]

{ #category : 'tests' }
OPUmlThemeTest >> testCommentIconUsesVectorShapeUpdatesThemeAndExportsSvg [

	| canvas diagram umlClass classShape commentIcon bubbleShape innerLines svgOutput |
	canvas := RSCanvas new.
	diagram := self newDiagramOn: canvas.
	umlClass := OPUMLClass new name: 'Documented'.
	umlClass ownedComments add: (OPUMLComment new body: 'Clarifies invariants').
	classShape := OPUmlClassShape in: diagram forModelElement: umlClass.

	OPDiagramTheme use: OPDiagramTheme light during: [ classShape renderIn: canvas ].
	commentIcon := classShape instVarNamed: #commentIcon.
	self assert: commentIcon roassalShape class equals: RSComposite.
	self assert: commentIcon extent equals: 16 @ 16.
	self assertEmpty: (canvas deepShapes select: [ :each | each isKindOf: RSBitmap ]).
	bubbleShape := commentIcon roassalShape propertyAt: #commentBubble.
	innerLines := commentIcon roassalShape propertyAt: #commentLines.
	self denyEmpty: innerLines.
	self assert: bubbleShape color equals: (Color fromHexString: 'B4D6E9').
	self assert: bubbleShape borderColor equals: (Color fromHexString: '54A3CB').
	innerLines do: [ :eachLine | self assert: eachLine borderColor equals: (Color fromHexString: '54A3CB') ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			diagram updateRenderFromTheme.
			self assert: bubbleShape color equals: (OPDiagramTheme dark adaptFillColor: (Color fromHexString: 'B4D6E9')).
			self assert: bubbleShape borderColor equals: (OPDiagramTheme dark adaptStrokeColor: (Color fromHexString: '54A3CB')).
			innerLines do: [ :eachLine |
				self assert: eachLine borderColor equals: (OPDiagramTheme dark adaptStrokeColor: (Color fromHexString: '54A3CB')) ] ].

	svgOutput := String streamContents: [ :stream |
			             canvas svgExporter
				             canvas: canvas;
				             exportToStream: stream ].
	self assert: (svgOutput includesSubstring: '<polyline') description: 'Vector comment icon must export polygon geometry to SVG'.
	self assert: (svgOutput includesSubstring: '<line') description: 'Vector comment icon must export inner lines to SVG'
]

{ #category : 'tests' }
OPUmlThemeTest >> testEdgeMarkersUpdateAcrossLightDarkAndExportOverride [

	| canvas diagram sourceClass targetClass sourceShape targetShape generalization generalizationShape association sourceEnd targetEnd associationShape standaloneMarker |
	canvas := RSCanvas new.
	diagram := self newDiagramOn: canvas.
	sourceClass := OPUMLClass new name: 'Sub'.
	targetClass := OPUMLClass new name: 'Super'.
	sourceShape := OPUmlClassShape in: diagram forModelElement: sourceClass.
	targetShape := OPUmlClassShape in: diagram forModelElement: targetClass.

	generalization := OPUMLGeneralization new
		                  specific: sourceClass;
		                  general: targetClass;
		                  yourself.
	generalizationShape := OPUmlGeneralizationShape in: diagram forModelElement: generalization.
	generalizationShape
		source: sourceShape;
		target: targetShape.

	sourceEnd := OPUMLProperty new
		             type: sourceClass;
		             aggregation: OPUMLAggregationKind composite;
		             yourself.
	targetEnd := OPUMLProperty new
		             type: targetClass;
		             aggregation: OPUMLAggregationKind shared;
		             yourself.
	association := OPUMLAssociation new.
	association memberEnds
		add: sourceEnd;
		add: targetEnd.
	association appliedStereotypes
		add: (self newStereotypeNamed: #SubQuantityOf);
		add: (self newStereotypeNamed: #MemberOf).
	associationShape := OPUmlAssociationShape in: diagram forModelElement: association.
	associationShape
		source: sourceShape;
		target: targetShape.

	OPDiagramTheme use: OPDiagramTheme light during: [
			sourceShape renderIn: canvas.
			targetShape renderIn: canvas.
			generalizationShape renderIn: canvas.
			associationShape renderIn: canvas.
			self assert: generalizationShape roassalShape color equals: OPDiagramTheme light inkColor.
			self assert: generalizationShape roassalShape markerEnd shape shape color equals: OPDiagramTheme light surfaceColor.
			self assert: associationShape roassalShape markerEnd shape shapes second color equals: OPDiagramTheme light surfaceColor ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			diagram updateRenderFromTheme.
			self assert: generalizationShape roassalShape color equals: OPDiagramTheme dark inkColor.
			self assert: generalizationShape roassalShape markerEnd shape shape color equals: OPDiagramTheme dark surfaceColor.
			self assert: generalizationShape roassalShape markerEnd shape shape borderColor equals: OPDiagramTheme dark inkColor.
			self assert: associationShape roassalShape markerEnd shape shapes first color equals: OPDiagramTheme dark inkColor.
			self assert: associationShape roassalShape markerEnd shape shapes second color equals: OPDiagramTheme dark surfaceColor.
			self assert: associationShape roassalShape markerStart shape shape shapes first color equals: OPDiagramTheme dark surfaceColor.
			self
				assert: associationShape roassalShape markerStart shape shape shapes first borderColor
				equals: OPDiagramTheme dark inkColor.

			"Simulate Light-theme export override while global live theme remains Dark"
			diagram useDiagramTheme: OPDiagramTheme light during: [
					diagram updateRenderFromTheme.
					self assert: generalizationShape roassalShape color equals: OPDiagramTheme light inkColor.
					self assert: generalizationShape roassalShape markerEnd shape shape color equals: OPDiagramTheme light surfaceColor.
					self assert: generalizationShape roassalShape markerEnd shape shape borderColor equals: OPDiagramTheme light inkColor.
					self assert: associationShape roassalShape markerEnd shape shapes second color equals: OPDiagramTheme light surfaceColor ].

			diagram updateRenderFromTheme.
			self assert: generalizationShape roassalShape markerEnd shape shape color equals: OPDiagramTheme dark surfaceColor.

			standaloneMarker := OPRSMarkerBuilder arrow.
			OPUmlEdge new colorMarker: standaloneMarker.
			self assert: standaloneMarker shape color equals: OPDiagramTheme dark inkColor ].

	OPUmlEdge new updateRenderFromTheme
]

{ #category : 'tests' }
OPUmlThemeTest >> testPackageShapeRendersAndUpdatesThemeLive [

	| canvas diagram profile packageShape ear nameLabel stereotypeLabel |
	canvas := RSCanvas new.
	diagram := self newDiagramOn: canvas.
	profile := OPUMLProfile new name: 'DomainProfile'.
	packageShape := OPUmlPackageShape in: diagram forModelElement: profile.

	OPDiagramTheme use: OPDiagramTheme light during: [ packageShape renderIn: canvas ].
	ear := packageShape instVarNamed: #ear.
	nameLabel := packageShape instVarNamed: #nameLabel.
	stereotypeLabel := packageShape instVarNamed: #stereotypeLabel.
	self assert: packageShape roassalShape color equals: OPDiagramTheme light surfaceColor.
	self assert: packageShape roassalShape borderColor equals: OPDiagramTheme light inkColor.
	self assert: ear color equals: OPDiagramTheme light surfaceColor.
	self assert: ear borderColor equals: OPDiagramTheme light inkColor.
	self assert: nameLabel color equals: OPDiagramTheme light textColor.
	self assert: stereotypeLabel color equals: OPDiagramTheme light textColor.

	OPDiagramTheme use: OPDiagramTheme dark during: [
			diagram updateRenderFromTheme.
			self assert: packageShape roassalShape color equals: OPDiagramTheme dark surfaceColor.
			self assert: packageShape roassalShape borderColor equals: OPDiagramTheme dark inkColor.
			self assert: ear color equals: OPDiagramTheme dark surfaceColor.
			self assert: ear borderColor equals: OPDiagramTheme dark inkColor.
			self assert: nameLabel color equals: OPDiagramTheme dark textColor.
			self assert: stereotypeLabel color equals: OPDiagramTheme dark textColor.
			self assert: packageShape fillColor equals: Color white.

			packageShape fillColor: Color paleYellow.
			packageShape updateRenderFromStyles.
			self assert: packageShape roassalShape color equals: (OPDiagramTheme dark adaptFillColor: Color paleYellow).
			self assert: ear color equals: (OPDiagramTheme dark adaptFillColor: Color paleYellow).
			self assert: packageShape fillColor equals: Color paleYellow ]
]
