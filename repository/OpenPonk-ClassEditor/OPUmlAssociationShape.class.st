"
An edge shape representing a UML association. Renders connection lines, navigability markers, and coordinates placement of end labels.
"
Class {
	#name : 'OPUmlAssociationShape',
	#superclass : 'OPUmlEdge',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'initialization' }
OPUmlAssociationShape >> createEndLabels [

	{ 
		OPUmlAssociationEndLabel.
		OPUmlMultiplicityLabel } do: [ :each | 
		(each in: self forModelElement: self modelElement memberEnds first)
			atSource ].
	{ 
		OPUmlAssociationEndLabel.
		OPUmlMultiplicityLabel } do: [ :each | 
		each in: self forModelElement: self modelElement memberEnds second ]
]

{ #category : 'initialization' }
OPUmlAssociationShape >> createOwnedElementsWithoutController [
	self ownedElements ifNotEmpty: [ ^ self ].
	{
		OPUmlAssociationLabel.
		OPUmlAssociationStereotypesLabel } do: [ :each | each in: self ].

	self createEndLabels
]

{ #category : 'accessing' }
OPUmlAssociationShape >> derivationDotMarker [

	^ OPRSMarkerBuilder circle
		  offset: 0;
		  yourself
]

{ #category : 'Roassal2 - accessing' }
OPUmlAssociationShape >> headMarker [

	^ self modelElement ifNotNil: [ :model | self markerShapeFor: model memberEnds second ]
]

{ #category : 'testing' }
OPUmlAssociationShape >> isDerivation [

	^ self modelElement isNotNil and: [ self modelElement appliedStereotypes anySatisfy: [ :each | each umlClassName = #Derivation ] ]
]

{ #category : 'accessing' }
OPUmlAssociationShape >> markerShapeFor: aProperty [

	(self ontoUmlDecoratorFor: aProperty) ifNotNil: [ :marker | ^ marker ].
	aProperty opposite aggregation = OPUMLAggregationKind composite ifTrue: [ ^ OPRSMarkerBuilder diamond ].
	aProperty opposite aggregation = OPUMLAggregationKind shared ifTrue: [ ^ OPRSMarkerBuilder diamond asEmptyMarker ].
	aProperty isNavigable ifTrue: [
		^ aProperty owningClass ifNotNil: [ OPRSMarkerBuilder arrowWithDot ] ifNil: [ OPRSMarkerBuilder arrow ] ].
	^ nil
]

{ #category : 'accessing' }
OPUmlAssociationShape >> ontoUmlDecoratorFor: aProperty [

	| stereoNames markerLetters |
	stereoNames := aProperty association appliedStereotypes collect: #umlClassName.
	((stereoNames includes: #Derivation) and: [ aProperty type isNotNil and: [ aProperty type oclIsKindOf: #Association ] ]) ifTrue: [
		^ self derivationDotMarker ].
	markerLetters := {
		                 (#SubQuantityOf -> $Q).
		                 (#SubCollectionOf -> $C).
		                 (#MemberOf -> $M) } asDictionary.
	aProperty opposite aggregation = OPUMLAggregationKind composite ifTrue: [
		stereoNames do: [ :each | markerLetters at: each ifPresent: [ :letter | ^ OPRSMarkerBuilder diamondWithLetter: letter ] ] ].
	aProperty opposite aggregation = OPUMLAggregationKind shared ifTrue: [
			stereoNames do: [ :each |
				markerLetters at: each ifPresent: [ :letter | ^ (OPRSMarkerBuilder diamondWithLetter: letter) asEmptyMarker ] ] ].
	^ nil
]

{ #category : 'testing' }
OPUmlAssociationShape >> supportsHidingLabelEnds [

	^ true
]

{ #category : 'Roassal2 - manipulation' }
OPUmlAssociationShape >> switchSourceAndTarget [

	| memberEnds firstEnd secondEnd |
	super switchSourceAndTarget.
	memberEnds := self modelElement memberEnds asArray.
	memberEnds size < 2 ifTrue: [ ^ self ].
	firstEnd := memberEnds first.
	secondEnd := memberEnds second.
	self ownedElements do: [ :each |
			each modelElement = firstEnd
				ifTrue: [ each modelElement: secondEnd ]
				ifFalse: [ each modelElement = secondEnd ifTrue: [ each modelElement: firstEnd ] ] ]
]

{ #category : 'Roassal2 - accessing' }
OPUmlAssociationShape >> tailMarker [

	^ self modelElement ifNotNil: [ :model | self markerShapeFor: model memberEnds first ]
]

{ #category : 'rendering' }
OPUmlAssociationShape >> updateLineStyle [

	self isDerivation
		ifTrue: [ self roassalShape dashed ]
		ifFalse: [ self roassalShape border style: nil ]
]

{ #category : 'rendering' }
OPUmlAssociationShape >> updateRenderFromModel [

	self updateLineStyle.
	super updateRenderFromModel
]
