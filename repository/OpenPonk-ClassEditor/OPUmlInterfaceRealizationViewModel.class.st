"
ViewModel for a UML InterfaceRealization relationship connecting an implementing classifier to its contract interface.
"
Class {
	#name : 'OPUmlInterfaceRealizationViewModel',
	#superclass : 'OPUmlElementViewModel',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel class >> modelClass [

	^ OPUMLInterfaceRealization
]

{ #category : 'construction' }
OPUmlInterfaceRealizationViewModel >> attachModelFrom: sourceViewModel to: targetViewModel [

	self model implementingClassifier: sourceViewModel model.
	self model contract: targetViewModel model
]

{ #category : 'private' }
OPUmlInterfaceRealizationViewModel >> basicRemoveModel [

	| implementingClassifier |
	implementingClassifier := self model implementingClassifier.
	implementingClassifier ifNotNil: [ :classifier | classifier interfaceRealizations remove: self model ifAbsent: [ ] ].
	self model contract: nil.
	self model implementingClassifier: nil
]

{ #category : 'construction' }
OPUmlInterfaceRealizationViewModel >> createModelFrom: sourceViewModel to: targetViewModel in: aParentModel [
	"An interface realization is structurally owned by its implementing classifier (source)."

	self model: self modelClass new.
	self attachModelFrom: sourceViewModel to: targetViewModel.
	self registerModelIn: sourceViewModel model.
	^ self model
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> creationPriority [
	"Edges must be created and rendered after connected nodes."

	^ 20
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> dependingOnElements [

	^ super dependingOnElements , {
		  self model contract.
		  self model implementingClassifier }
]

{ #category : 'forms' }
OPUmlInterfaceRealizationViewModel >> descriptionContract [

	<magritteDescription>
	^ MAStringDescription new
		  beReadOnly;
		  accessor: (MAPluggableAccessor new
				   readBlock: [ :me | me model contract ifNotNil: [ :contract | contract name ] ifNil: [ '' ] ];
				   yourself);
		  label: 'Contract';
		  priority: 1;
		  yourself
]

{ #category : 'forms' }
OPUmlInterfaceRealizationViewModel >> descriptionImplementingClassifier [

	<magritteDescription>
	^ MAStringDescription new
		  beReadOnly;
		  accessor: (MAPluggableAccessor new
				   readBlock: [ :me | me model implementingClassifier ifNotNil: [ :classifier | classifier name ] ifNil: [ '' ] ];
				   yourself);
		  label: 'Implementing Classifier';
		  priority: 2;
		  yourself
]

{ #category : 'forms' }
OPUmlInterfaceRealizationViewModel >> descriptionName [

	^ nil
]

{ #category : 'forms' }
OPUmlInterfaceRealizationViewModel >> descriptionStereotype [

	<magritteDescription>
	^ self descriptionStereotypeContent
]

{ #category : 'forms' }
OPUmlInterfaceRealizationViewModel >> descriptionVisibility [

	^ nil
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> findParentViewModel [

	^ (self registry viewModelFor: self model implementingClassifier) packageViewModel
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> icon [

	^ OPUmlIcons interfaceRealizationIcon
]

{ #category : 'printing' }
OPUmlInterfaceRealizationViewModel >> modelDisplayStringOn: aStream [

	| implementingName contractName |
	implementingName := (self model implementingClassifier ifNotNil: [ :classifier | classifier name ]) ifNil: [ '?' ].
	contractName := (self model contract ifNotNil: [ :contract | contract name ]) ifNil: [ '?' ].
	aStream nextPutAll: implementingName.
	aStream nextPutAll: ' => '.
	aStream nextPutAll: contractName.
	aStream space.
	aStream nextPutAll: '(InterfaceRealization)'
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> modelSource [

	^ self model ifNotNil: [ :activeModel | activeModel implementingClassifier ]
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationViewModel >> modelTarget [

	^ self model ifNotNil: [ :activeModel | activeModel contract ]
]

{ #category : 'connecting' }
OPUmlInterfaceRealizationViewModel >> parentContainerModel [
	"Interface realization is structurally owned by its implementing classifier."

	^ self model implementingClassifier
]

{ #category : 'registering' }
OPUmlInterfaceRealizationViewModel >> registerModelIn: aParentModel [
	"Restore the interface realization into its owning behaviored classifier container."

	self
		assert: ((aParentModel isKindOf: OPUMLMetaElement) and: [ aParentModel oclIsKindOf: #BehavioredClassifier ])
		description: 'Interface realization must be contained in a behaviored classifier'.

	self model implementingClassifier: aParentModel.
	aParentModel interfaceRealizations addIfNotPresent: self model
]
