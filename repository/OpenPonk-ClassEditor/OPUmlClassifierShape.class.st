"
The base shape for UML classifiers, coordinating compartments, stereotype labels, comment icons, and connection handles.
"
Class {
	#name : 'OPUmlClassifierShape',
	#superclass : 'OPUmlCompartmentableShape',
	#traits : 'OPTColoredAsFillAndBorderColoredAsStroke + OPTUmlPackageableShape',
	#classTraits : 'OPTColoredAsFillAndBorderColoredAsStroke classTrait + OPTUmlPackageableShape classTrait',
	#instVars : [
		'stereotypeLabel',
		'commentIcon',
		'adornmentCreationBlock'
	],
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'ston-core' }
OPUmlClassifierShape class >> stonAllInstVarNames [
	"Override to encode my instances using a custom set of instance variables or to define their order."

	^ super stonAllInstVarNames , #( #stereotypeLabel #commentIcon )
]

{ #category : 'accessing' }
OPUmlClassifierShape >> adornmentCreationBlock: aBlock [

	adornmentCreationBlock := aBlock
]

{ #category : 'initialization' }
OPUmlClassifierShape >> createLabel: aLabelShapeClass [

	| labelContainer |
	labelContainer := OPUmlCompartmentableLabel in: self.
	aLabelShapeClass in: labelContainer.
	self ownedElements: (self ownedElements sorted: [ :a :b |
			 a = labelContainer or: [
				 b ~= labelContainer and: [
					 (self ownedElements indexOf: a)
					 < (self ownedElements indexOf: b) ] ] ]).
	^ labelContainer
]

{ #category : 'initialization' }
OPUmlClassifierShape >> createOwnedElementsWithoutController [

	(self ownedElements anySatisfy: [ :any |
		 any ownedElements anySatisfy: [ :anyInner |
			 anyInner isKindOf: OPUmlClassifierNameLabel ] ]) ifTrue: [ ^ self ].
	self createLabel: OPUmlClassifierNameLabel
]

{ #category : 'rendering' }
OPUmlClassifierShape >> hasModelComments [

	| ownedComments |
	ownedComments := self modelElement ownedComments.
	^ ownedComments isNotNil and: [ 
		  ownedComments anySatisfy: [ :any | 
			  any body isNotNil and: [ any body isNotEmpty ] ] ]
]

{ #category : 'rendering' }
OPUmlClassifierShape >> minExtent [

	^ 100 @ 61
]

{ #category : 'removing' }
OPUmlClassifierShape >> remove [
	"Reset internal references to owned diagram elements before destruction."
	stereotypeLabel := nil.
	commentIcon := nil.
	super remove
]

{ #category : 'rendering' }
OPUmlClassifierShape >> removeRender [
	super removeRender
]

{ #category : 'interactions' }
OPUmlClassifierShape >> selectableInteraction [

	| selectableInteraction |
	selectableInteraction := super selectableInteraction.
	adornmentCreationBlock ifNil: [ ^ selectableInteraction ].
	selectableInteraction highlightAdornments: [ :builder |
		builder horizontalLocation
			outer;
			right.
		builder verticalLocation
			inner;
			top.
		builder directionDown.
		adornmentCreationBlock value: builder ].
	^ selectableInteraction
]

{ #category : 'rendering' }
OPUmlClassifierShape >> separatorColor [

	^ self renderedBorderColor
]

{ #category : 'accessing' }
OPUmlClassifierShape >> stereotypeLabel [
	^ stereotypeLabel
]

{ #category : 'accessing' }
OPUmlClassifierShape >> stereotypes [

	^ self stereotypesLabelClass new
		  modelElement: self modelElement;
		  stereotypeNames
]

{ #category : 'rendering' }
OPUmlClassifierShape >> stereotypesLabelClass [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
OPUmlClassifierShape >> styleTypeNames [
	| names |
	names := OrderedCollection new.
	self stereotypes do: [ :eachStereotypeName |
		names addIfNotPresent: '«' , eachStereotypeName asString , '»'.
		names addIfNotPresent: eachStereotypeName asString ].
	self modelElement ifNotNil: [ :model |
		(model respondsTo: #umlClassName) ifTrue: [
			names addIfNotPresent: model umlClassName asString ] ].
	super styleTypeNames do: [ :eachName | names addIfNotPresent: eachName ].
	^ names
]

{ #category : 'rendering' }
OPUmlClassifierShape >> updateCommentIcon [

	self hasModelComments ifFalse: [
		commentIcon ifNotNil: [
			commentIcon remove.
			commentIcon := nil ].
		^ self ].

	commentIcon ifNil: [ commentIcon := OPUmlCommentIcon in: self ].

	commentIcon isRendered ifTrue: [ ^ self ].

	self isRendered ifFalse: [ ^ self ].

	commentIcon renderIn: self canvas
]

{ #category : 'rendering' }
OPUmlClassifierShape >> updateRenderFromModel [

	self updateStereotype.
	self compartments do: #sortOwnedElements.
	self updateCommentIcon.
	super updateRenderFromModel.
	self updateRenderFromStyles
]

{ #category : 'rendering' }
OPUmlClassifierShape >> updateStereotype [

	self stereotypes ifEmpty: [ 
		stereotypeLabel ifNotNil: [ 
			stereotypeLabel remove.
			stereotypeLabel := nil ].
		^ self ].

	stereotypeLabel ifNotNil: [ ^ self ].

	stereotypeLabel := self createLabel: self stereotypesLabelClass.

	self isRendered ifTrue: [ stereotypeLabel renderIn: self canvas ]
]
