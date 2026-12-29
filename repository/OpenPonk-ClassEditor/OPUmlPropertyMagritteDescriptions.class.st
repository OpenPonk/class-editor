"
I act as a builder for Magritte descriptions specifically targeted at UML properties (attributes and association ends). I generate form fields for configuring multiplicity, default values, aggregation, navigability, and types.
"
Class {
	#name : 'OPUmlPropertyMagritteDescriptions',
	#superclass : 'Object',
	#instVars : [
		'labelPrefix',
		'reader'
	],
	#category : 'OpenPonk-ClassEditor-Forms',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Forms'
}

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions class >> descriptionDefaultValueForReader: aReaderBlock label: aLabel [

	^ MAStringDescription new
		  accessor: (MAPluggableAccessor
				   read: [ :targetViewModel |
						   | defaultValue |
						   defaultValue := (aReaderBlock value: targetViewModel) defaultValue.
						   ((defaultValue isKindOf: OPUMLOpaqueExpression) and: [ defaultValue bodies isNotEmpty ])
							   ifTrue: [ defaultValue bodies first ]
							   ifFalse: [ '' ] ]
				   write: [ :targetViewModel :newValue |
						   | property |
						   property := aReaderBlock value: targetViewModel.
						   property defaultValue ifNil: [ property defaultValue: OPUMLOpaqueExpression new ].
						   (property defaultValue isKindOf: OPUMLOpaqueExpression) ifTrue: [
									   property defaultValue bodies: ((newValue isNil or: [ newValue isEmpty ])
												    ifTrue: [ #(  ) ]
												    ifFalse: [ { newValue } ]) ].
						   targetViewModel modelChanged ]);
		  label: aLabel;
		  priority: 42;
		  yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions class >> descriptionMultiplicityForReader: aReaderBlock [

	^ MASingleOptionDescription new
		  beRequired;
		  beExtensible;
		  options: #( '0..1' '1..1' '0..*' '1..*' );
		  reference: MAStringDescription new;
		  addCondition: [ :value | OPUmlElementViewModel isValidMultiplicityString: value ]
		  labelled: 'Invalid multiplicity (use e.g. *, 1, 0..1, 1..*, 2..5)';
		  accessor: (MAPluggableAccessor
				   read: [ :targetViewModel |
						   | property |
						   property := aReaderBlock value: targetViewModel.
						   String streamContents: [ :stream |
									   stream print: property lowerBound.
									   stream << '..'.
									   stream << property upperBound asString ] ]
				   write: [ :targetViewModel :newValue |
						   targetViewModel writeMultiplicityFrom: newValue to: (aReaderBlock value: targetViewModel).
						   targetViewModel modelChanged ]);
		  label: 'Multiplicity';
		  priority: 9;
		  beSorted;
		  yourself
]

{ #category : 'instance creation' }
OPUmlPropertyMagritteDescriptions class >> reader: aBlock labelPrefix: aLabelPrefix [
	^ self new
		setReader: aBlock labelPrefix: aLabelPrefix;
		yourself
]

{ #category : 'accessing' }
OPUmlPropertyMagritteDescriptions >> descriptionAccessor: aSymbol [
	^ MAPluggableAccessor
		  read: [ :targetViewModel | (reader value: targetViewModel) perform: aSymbol ]
		  write: [ :targetViewModel :newValue |
			  (reader value: targetViewModel)
				  perform: (aSymbol , ':') asSymbol
				  with: newValue.
			  targetViewModel ifNotNil: [ targetViewModel modelChanged ] ]
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionAggregation [

	<magritteDescription>
	
	self flag: 'The commented out code used to work a LONG time ago'
	"| property association isDependentOnMultiplicity |
	property := reader value: reader receiver.
	association := property association.
	isDependentOnMultiplicity := association appliedStereotypes 
		                             anySatisfy: [ :any | 
		                             any oclIsKindOf: #SubQuantityOf ]".
	^ MASingleOptionDescription new
		  visible: true "isDependentOnMultiplicity not";
		  optionsAndLabels: { 
				  (OPUMLAggregationKind none -> 'none').
				  (OPUMLAggregationKind shared -> 'shared').
				  (OPUMLAggregationKind composite -> 'composite') };
		  reference: MAStringDescription new;
		  accessor: (self descriptionAccessor: #aggregation);
		  label: 'Aggregation';
		  priority: 3;
		  beSorted;
		  yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionDefaultValue [

	<magritteDescription>
	^ self class descriptionDefaultValueForReader: reader label: labelPrefix , 'Default Value'
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsDerived [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isDerived);
		label: 'Is Derived';
		priority: 15;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsNavigable [
	<magritteDescription>
	^ MABooleanDescription new
		  accessor: (MAPluggableAccessor
				   read: [ :targetViewModel | (reader value: targetViewModel) isNavigable ]
				   write: [ :targetViewModel :newValue |
					   targetViewModel
						   writeNavigability: newValue
						   to: (reader value: targetViewModel).
					   targetViewModel modelChanged ]);
		  label: 'Is Navigable';
		  priority: 10;
		  yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsOrdered [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isOrdered);
		label: 'Is Ordered';
		priority: 35;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsReadOnly [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isReadOnly);
		label: 'Is Read Only';
		priority: 14;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsStatic [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isStatic);
		label: 'Is Static';
		priority: 11;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionIsUnique [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: (self descriptionAccessor: #isUnique);
		label: 'Is Unique';
		priority: 36;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionMultiplicity [

	<magritteDescription>
	^ self class descriptionMultiplicityForReader: reader
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionName [
	<magritteDescription>
	^ MAStringDescription new
		accessor: (self descriptionAccessor: #name);
		label: 'Name';
		priority: 2;
		yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionType [

	<magritteDescription>
	^ MAStringDescription new
		  beReadOnly;
		  accessor: (MAPluggableAccessor
				   read: [ :targetViewModel |
					   (reader value: targetViewModel) type ifNil: [ '' ] ifNotNil: [ :type | type name ifNil: [ '' ] ] ]
				   write: [ :targetViewModel :newValue |  ]);
		  label: labelPrefix;
		  priority: 1;
		  yourself
]

{ #category : 'descriptions' }
OPUmlPropertyMagritteDescriptions >> descriptionVisibility [
	<magritteDescription>
	^ MASingleOptionDescription new
		optionsAndLabels:
			{nil -> ''.
			OPUMLVisibilityKind public -> 'public'.
			OPUMLVisibilityKind protected -> 'protected'.
			OPUMLVisibilityKind private -> 'private'.
			OPUMLVisibilityKind new package -> 'package'};
		reference: MAStringDescription new;
		accessor: (self descriptionAccessor: #visibility);
		label: 'Visibility';
		priority: 8;
		beSorted;
		yourself
]

{ #category : 'initialization' }
OPUmlPropertyMagritteDescriptions >> setReader: aModelReader labelPrefix: aLabelPrefix [
	reader := aModelReader.
	labelPrefix := aLabelPrefix
]
