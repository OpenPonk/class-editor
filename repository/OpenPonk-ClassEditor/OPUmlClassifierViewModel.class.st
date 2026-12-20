"
I am the abstract base ViewModel for UML Classifiers (such as Class or Enumeration). I handle logic for packageable elements and their diagram removal.
"
Class {
	#name : 'OPUmlClassifierViewModel',
	#superclass : 'OPUmlElementViewModel',
	#traits : 'OPTUmlPackageableElementViewModel',
	#classTraits : 'OPTUmlPackageableElementViewModel classTrait',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'testing' }
OPUmlClassifierViewModel class >> isAbstract [

	^ self = OPUmlClassifierViewModel
]

{ #category : 'accessing' }
OPUmlClassifierViewModel >> childrenModels [

	^ super childrenModels , self model generalizations
]

{ #category : 'construction' }
OPUmlClassifierViewModel >> createModelIn: aParentModel [

	^ (super createModelIn: aParentModel)
		  name: self modelClassName;
		  yourself
]

{ #category : 'accessing' }
OPUmlClassifierViewModel >> dependentElements [

	| dependents |
	dependents := (super dependentElements reject: [ :any | (any isKindOf: OPUMLProperty) and: [ any association isNotNil ] ])
		              asOrderedCollection.
	self allOwnedElementsInModelDo: [ :element |
			(element oclIsKindOf: #Association) ifTrue: [
					(element memberEnds anySatisfy: [ :end | end type = self model or: [ end owningClass = self model ] ]) ifTrue: [
						dependents add: element ] ].
			(element oclIsKindOf: #Generalization) ifTrue: [
				(element general = self model or: [ element specific = self model ]) ifTrue: [ dependents add: element ] ].
			(element oclIsKindOf: #InterfaceRealization) ifTrue: [
				(element contract = self model or: [ element implementingClassifier = self model ]) ifTrue: [ dependents add: element ] ] ].
	^ dependents
		  removeDuplicates;
		  asArray
]

{ #category : 'accessing' }
OPUmlClassifierViewModel >> modelClassName [
	^ self subclassResponsibility
]

{ #category : 'construction' }
OPUmlClassifierViewModel >> registerModelIn: aParentModel [
	aParentModel packagedElements add: self model
]

{ #category : 'validation' }
OPUmlClassifierViewModel >> validate [

	super validate.
	self model ownedAttributes do: [ :each | self validateProperty: each ]
]
