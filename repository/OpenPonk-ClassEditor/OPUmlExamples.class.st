"
I provide a collection of executable examples demonstrating the OpenPonk UML Class Diagram editor. I can generate sample models (like classes, generalizations, enumerations, and profiles) to populate the canvas for testing or demonstration.
"
Class {
	#name : 'OPUmlExamples',
	#superclass : 'Object',
	#category : 'OpenPonk-ClassEditor-Examples',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Examples'
}

{ #category : 'accessing' }
OPUmlExamples class >> emptyEnumeration [

	^ OPUMLEnumeration new name: 'VisibilityKind'
]

{ #category : 'accessing' }
OPUmlExamples class >> emptyModel [

	<script: 'self emptyModel inspect'>
	^ OPUMLPackage new name: 'Empty Model'
]

{ #category : 'examples' }
OPUmlExamples class >> emptyProfile [

	<script: 'self emptyProfile inspect'>
	^ OPUMLProfile new
		  name: 'Profile';
		  yourself
]

{ #category : 'accessing' }
OPUmlExamples class >> enumerationWithLiterals [

	| enumeration |
	enumeration := self emptyEnumeration.
	#( public private protected package ) do: [ :each |
		| literal |
		literal := OPUMLEnumerationLiteral new name: each.
		enumeration ownedLiterals add: literal ].
	^ enumeration
]

{ #category : 'examples' }
OPUmlExamples class >> exampleAlcoholAndBarrel [
	"Answers a model containing Alcohol, Beer, and Barrel classes connected by associations with an applied stereotype, independent of OntoUML."

	<script: 'self exampleAlcoholAndBarrel inspect'>
	| model barrelClass beerClass alcoholClass containmentAssociation subQuantityAssociation barrelProperty beerProperty alcoholProperty beerSubProperty stereotype |
	model := self emptyModel.
	model name: 'Alcohol and Barrel Model'.

	barrelClass := OPUMLClass new name: 'Barrel'.
	beerClass := OPUMLClass new name: 'Beer'.
	alcoholClass := OPUMLClass new name: 'Alcohol'.

	stereotype := OPUMLStereotype new name: 'Liquid'.
	alcoholClass appliedStereotypes add: stereotype.

	containmentAssociation := OPUMLAssociation new name: 'contains'.
	(barrelProperty := OPUMLProperty new)
		name: 'barrel';
		lowerValue: (OPUMLLiteralInteger new value: 1);
		upperValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		owningAssociation: containmentAssociation;
		type: barrelClass.
	(beerProperty := OPUMLProperty new)
		name: 'beer';
		lowerValue: (OPUMLLiteralInteger new value: 1);
		upperValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		aggregation: OPUMLAggregationKind composite;
		owningAssociation: containmentAssociation;
		type: beerClass.

	subQuantityAssociation := OPUMLAssociation new name: 'subQuantity'.
	(beerSubProperty := OPUMLProperty new)
		name: 'sourceBeer';
		lowerValue: (OPUMLLiteralInteger new value: 1);
		upperValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		owningAssociation: subQuantityAssociation;
		type: beerClass.
	(alcoholProperty := OPUMLProperty new)
		name: 'alcohol';
		lowerValue: (OPUMLLiteralInteger new value: 1);
		upperValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		aggregation: OPUMLAggregationKind composite;
		owningAssociation: subQuantityAssociation;
		type: alcoholClass.

	model packagedElements: {
			barrelClass.
			beerClass.
			alcoholClass.
			containmentAssociation.
			subQuantityAssociation } asOrderedCollection.

	^ model
]

{ #category : 'accessing' }
OPUmlExamples class >> exampleGeneralizationSets [

	<script: 'self exampleGeneralizationSets inspect'>
	| model insuredItem house car insuredHouse nonInsuredHouse houseSet insuredSet |
	model := self emptyModel.
	model name: 'Generalization Sets'.
	insuredItem := OPUMLClass new name: 'InsuredItem'.
	house := OPUMLClass new name: 'House'.
	car := OPUMLClass new name: 'Car'.
	insuredHouse := OPUMLClass new name: 'InsuredHouse'.
	nonInsuredHouse := OPUMLClass new name: 'NonInsuredHouse'.
	houseSet := OPUMLGeneralizationSet new
		            name: 'house gs';
		            isDisjoint: true.
	insuredSet := OPUMLGeneralizationSet new
		              name: 'insured gs';
		              isDisjoint: true;
		              isCovering: true.
	houseSet generalizations
		add: (OPUMLGeneralization new
				 general: insuredItem;
				 specific: car);
		add: (OPUMLGeneralization new
				 general: insuredItem;
				 specific: insuredHouse).
	insuredSet generalizations
		add: (OPUMLGeneralization new
				 general: house;
				 specific: insuredHouse);
		add: (OPUMLGeneralization new
				 general: house;
				 specific: nonInsuredHouse).
	model packagedElements: {
			insuredItem.
			house.
			car.
			insuredHouse.
			nonInsuredHouse.
			houseSet.
			insuredSet } asOrderedCollection.
	^ model
]

{ #category : 'examples' }
OPUmlExamples class >> exampleInterfaces [

	<script: 'self exampleInterfaces inspect'>
	| model serializable printable document serializeOperation printOperation formatAttribute titleAttribute documentPrintOperation |
	model := self emptyModel.
	model name: 'Interfaces'.

	serializable := OPUMLInterface new name: 'Serializable'.
	serializeOperation := OPUMLOperation new name: 'serialize'.
	serializable ownedOperations add: serializeOperation.

	printable := OPUMLInterface new name: 'Printable'.
	formatAttribute := OPUMLProperty new
		                   name: 'format';
		                   type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'String');
		                   yourself.
	printOperation := OPUMLOperation new name: 'print'.
	printable ownedAttributes add: formatAttribute.
	printable ownedOperations add: printOperation.
	OPUMLGeneralization new
		general: serializable;
		specific: printable.

	document := OPUMLClass new name: 'Document'.
	titleAttribute := OPUMLProperty new
		                  name: 'title';
		                  type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'String');
		                  yourself.
	documentPrintOperation := OPUMLOperation new name: 'print'.
	document ownedAttributes add: titleAttribute.
	document ownedOperations add: documentPrintOperation.
	OPUMLInterfaceRealization new
		implementingClassifier: document;
		contract: printable.

	model packagedElements
		add: serializable;
		add: printable;
		add: document.
	^ model
]

{ #category : 'examples' }
OPUmlExamples class >> examplePackageArchitecture [
	<script: 'self examplePackageArchitecture inspect'>
	| rootPackage clientPackage typesPackage securityProfile statusEnumeration activeLiteral pendingLiteral typesImport profileImport |
	rootPackage := OPUMLPackage new name: 'ECommerceSystem'.
	clientPackage := OPUMLPackage new name: 'ClientModule'.
	typesPackage := OPUMLPackage new name: 'CommonTypes'.
	securityProfile := OPUMLProfile new name: 'SecurityProfile'.

	statusEnumeration := OPUMLEnumeration new name: 'CustomerStatus'.
	activeLiteral := OPUMLEnumerationLiteral new name: 'Active'.
	pendingLiteral := OPUMLEnumerationLiteral new name: 'Pending'.
	statusEnumeration ownedLiterals add: activeLiteral; add: pendingLiteral.
	typesPackage packagedElements add: statusEnumeration.

	typesImport := OPUMLPackageImport new
		importedPackage: typesPackage;
		importingNamespace: clientPackage.
	clientPackage packageImports add: typesImport.

	profileImport := OPUMLPackageImport new
		importedPackage: securityProfile;
		importingNamespace: clientPackage.
	clientPackage packageImports add: profileImport.

	rootPackage packagedElements add: clientPackage.
	rootPackage packagedElements add: typesPackage.
	rootPackage packagedElements add: securityProfile.

	^ rootPackage
]

{ #category : 'accessing' }
OPUmlExamples class >> exampleRichClass [

	<script: 'self exampleRichClass inspect'>
	| model  |
	model := self emptyModel.
	model name: 'Rich Class Model'.
	model packagedElements add: self richClass.
	^ model
]

{ #category : 'examples' }
OPUmlExamples class >> exampleSecurityProfile [
	<script: 'self exampleSecurityProfile inspect'>
	| profile stereotype baseClass extension extensionEnd baseProperty |
	profile := OPUMLProfile new name: 'SecurityProfile'.
	stereotype := OPUMLStereotype new name: 'Secured'.
	baseClass := OPUMLClass new name: 'Component'.

	extension := OPUMLExtension new name: 'Secured_Component'.
	extensionEnd := OPUMLExtensionEnd new
		name: 'extension_Secured';
		type: stereotype;
		owningAssociation: extension;
		association: extension.
	baseProperty := OPUMLProperty new
		name: 'base_Component';
		type: baseClass;
		owningClass: stereotype;
		owningAssociation: nil;
		association: extension.

	extension memberEnds add: extensionEnd; add: baseProperty.
	extension ownedEnd: extensionEnd.
	stereotype ownedAttributes add: baseProperty.

	profile packagedElements add: stereotype.
	profile packagedElements add: baseClass.
	profile packagedElements add: extension.

	^ profile
]

{ #category : 'accessing' }
OPUmlExamples class >> exampleSimpleAssociation [

	<script: 'self exampleSimpleAssociation inspect'>
	| element ownedComment comment owningElement assoc model |
	model := self emptyModel.
	model name: 'Simple Association'.
	element := OPUMLClass new name: 'Element'.
	comment := OPUMLClass new name: 'Comment'.
	assoc := OPUMLAssociation new.
	(ownedComment := OPUMLProperty new)
		name: 'ownedComment';
		lowerValue: (OPUMLLiteralInteger new value: 0);
		upperValue: (OPUMLLiteralUnlimitedNatural new value: '*');
		aggregation: OPUMLAggregationKind composite;
		owningClass: element;
		type: comment.
	(owningElement := OPUMLProperty new)
		name: 'owningElement';
		owningAssociation: assoc;
		type: element.
	assoc
		name: 'comments';
		memberEnds: {
				ownedComment.
				owningElement } asOrderedCollection.
	model packagedElements: {
			element.
			comment.
			assoc } asOrderedCollection.
	^ model
]

{ #category : 'accessing' }
OPUmlExamples class >> exampleSimpleGeneralization [

	<script: 'self exampleSimpleGeneralization inspect'>
	| cls cls2 model |
	model := self emptyModel.
	model name: 'Simple Generalization'.
	cls := OPUMLClass new name: 'Item'.
	cls2 := OPUMLClass new name: 'Thing'.
	OPUMLGeneralization new
		general: cls2;
		specific: cls.
	model packagedElements: {
			cls.
			cls2 } asOrderedCollection.
	^ model
]

{ #category : 'examples' }
OPUmlExamples class >> openExample: aModel [

	| project |
	project := OPProject named: 'UML Example'.
	project addModel: aModel.
	^ (OPWorkbench openProject: project) showAllElementsInAllDiagrams
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleEmptyModel [

	<example>
	^ self openExample: self emptyModel
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleEmptyProfile [

	<example>
	^ self openExample: self emptyProfile
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleGeneralizationSets [

	<example>
	^ self openExample: self exampleGeneralizationSets
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleRichClass [

	<example>
	^ self openExample: self exampleRichClass
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleSimpleAssociation [

	<example>
	^ self openExample: self exampleSimpleAssociation
]

{ #category : 'examples' }
OPUmlExamples class >> openExampleSimpleGeneralization [

	<example>
	^ self openExample: self exampleSimpleGeneralization
]

{ #category : 'accessing' }
OPUmlExamples class >> richClass [

	| class stateMachine comment enum |
	class := OPUMLClass new name: 'CompleteClass'.
	class isAbstract: true.
	#( 'Boolean' 'Integer' 'Real' 'String' 'UnlimitedNatural' ) do: [
		:each |
		| type |
		type := OPUMLXMISpecsStorage primitiveTypeNamed: each.
		class ownedAttributes add: (OPUMLProperty new
				 name: 'primitive' , each;
				 type: type) ].
	comment := OPUMLXMISpecsStorage metaClassNamed: 'Comment'.
	stateMachine := OPUMLXMISpecsStorage metaClassNamed: 'StateMachine'.
	class ownedAttributes add: (OPUMLProperty new
			 name: 'derived';
			 isDerived: true).
	class ownedAttributes add: (OPUMLProperty new
			 name: 'comments';
			 type: comment;
			 lowerValue: (OPUMLLiteralInteger new value: 0);
			 upperValue: (OPUMLLiteralUnlimitedNatural new value: '*')).
	class ownedAttributes add: (OPUMLProperty new
			 name: 'static';
			 type: stateMachine;
			 isStatic: true).
	class ownedOperations add: (OPUMLOperation new name: 'basicMethod').
	enum := (OPUMLXMISpecsStorage umlMetamodel packagedElements
		         flatCollect: #packagedElements) detect: [ :each |
		        each name = 'VisibilityKind' ].
	"	class ownedOperations
		add:
			((OPUMLOperation new name: 'staticMethod')
				in: [ :op | 
					op ownedParameters
						add:
							(OPUMLParameter new
								name: 'enum';
								type: enum) ];
				isStatic: true)."
	class ownedOperations add:
		((OPUMLOperation new name: 'abstractMethod')
			 in: [ :op |
				 op ownedParameters
					 add: (OPUMLParameter new
							  name: 'return';
							  type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'String');
							  direction: OPUMLParameterDirectionKind return);
					 add: (OPUMLParameter new
							  name: 'arg1';
							  type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'Integer'));
					 add: (OPUMLParameter new
							  name: 'arg2';
							  type: stateMachine;
							  lowerValue: (OPUMLLiteralInteger new value: 0);
							  upperValue: (OPUMLLiteralUnlimitedNatural new value: 1)) ];
			 isAbstract: true).
	^ class
]
