"
I am the ViewModel for UML Generalizations, managing the relationship between a specific classifier and a more general classifier.
"
Class {
	#name : 'OPUmlGeneralizationViewModel',
	#superclass : 'OPUmlElementViewModel',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlGeneralizationViewModel class >> modelClass [ ^ OPUMLGeneralization
]

{ #category : 'construction' }
OPUmlGeneralizationViewModel >> attachModelFrom: sourceViewModel to: targetViewModel [

	self model specific: sourceViewModel model.
	self model general: targetViewModel model
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> auxiliaryRemovalCommandsIn: aProjectController [

	| generalizationSets targetPackageModel updateCommand |
	generalizationSets := self model generalizationSets.
	generalizationSets ifEmpty: [ ^ super auxiliaryRemovalCommandsIn: aProjectController ].
	targetPackageModel := self parentPackageViewModel ifNotNil: [ :parentPackageViewModel | parentPackageViewModel model ].
	updateCommand := OPUmlUpdateGeneralizationSetsCommand new.
	updateCommand viewModelRegistry: self registry.
	generalizationSets copy do: [ :eachSet |
			(eachSet generalizations anySatisfy: [ :each | each ~~ self model ])
				ifTrue: [ updateCommand recordMembershipChangeOn: eachSet added: #(  ) removed: { self model } ]
				ifFalse: [
						| owningPackageModel |
						owningPackageModel := (self findOwningPackageFor: eachSet) ifNil: [ targetPackageModel ].
						owningPackageModel
							ifNotNil: [ :packageModel |
								updateCommand recordRemoveSet: eachSet fromPackage: packageModel generalizations: eachSet generalizations asArray ]
							ifNil: [ updateCommand recordMembershipChangeOn: eachSet added: #(  ) removed: { self model } ] ] ].
	^ (super auxiliaryRemovalCommandsIn: aProjectController) copyWith: updateCommand
]

{ #category : 'private' }
OPUmlGeneralizationViewModel >> basicRemoveModel [

	| targetPackageModel specificClassifier |
	targetPackageModel := self parentPackageViewModel ifNotNil: [ :parentPackageViewModel | parentPackageViewModel model ].
	specificClassifier := self model specific.

	self model generalizationSets copy do: [ :eachSet |
			eachSet generalizations remove: self model ifAbsent: [ ].
			eachSet generalizations ifEmpty: [
					| owningPackageModel |
					owningPackageModel := (self findOwningPackageFor: eachSet) ifNil: [ targetPackageModel ].
					owningPackageModel ifNotNil: [ :packageModel | packageModel packagedElements remove: eachSet ifAbsent: [ ] ] ] ].

	specificClassifier ifNotNil: [ :specific | specific generalizations remove: self model ifAbsent: [ ] ].

	self model general: nil.
	self model specific: nil
]

{ #category : 'construction' }
OPUmlGeneralizationViewModel >> createModelFrom: sourceViewModel to: targetViewModel in: aParentModel [
	"A generalization is structurally owned by its specific classifier (source)."

	self model: self modelClass new.
	self attachModelFrom: sourceViewModel to: targetViewModel.
	self registerModelIn: sourceViewModel model.
	^ self model
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> creationPriority [
	"Edges must be created and rendered after connected nodes."
	^ 20
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> dependingOnElements [

	^ super dependingOnElements , {
		  self model general.
		  self model specific }
]

{ #category : 'forms' }
OPUmlGeneralizationViewModel >> descriptionGeneral [

	<magritteDescription>
	^ MAStringDescription new
		  beReadOnly;
		  accessor: (MAPluggableAccessor new
				   readBlock: [ :me | me model general ifNotNil: [ :general | general name ] ifNil: [ '' ] ];
				   yourself);
		  label: 'General';
		  priority: 1;
		  yourself
]

{ #category : 'forms' }
OPUmlGeneralizationViewModel >> descriptionGeneralizationSets [

	<magritteDescription>
	^ MAToManyRelationDescription new
		  display: [ :set |
			  String streamContents: [ :stream |
					  stream << ' - '
					  << ((set name isNil or: [ set name trim isEmpty ])
							   ifTrue: [ 'generalization set' ]
							   ifFalse: [ set name ]) << ' ('
					  << (set generalizations size pluralize: 'generalization')
					  << ')' ] ];
		  accessor: (MAPluggableAccessor
				   read: [ :me | me model generalizationSets ]
				   write: [ :me :newValue |
					   self error:
							   'Direct manipulation only via '
							   , OPUmlGeneralizationEditor name ]);
		  label: 'Generalization Sets';
		  priority: 5;
		  yourself
]

{ #category : 'forms' }
OPUmlGeneralizationViewModel >> descriptionName [
	^ nil
]

{ #category : 'forms' }
OPUmlGeneralizationViewModel >> descriptionSpecific [

	<magritteDescription>
	^ MAStringDescription new
		  beReadOnly;
		  accessor: (MAPluggableAccessor new
				   readBlock: [ :me | me model specific ifNotNil: [ :specific | specific name ] ifNil: [ '' ] ];
				   yourself);
		  label: 'Specific';
		  priority: 2;
		  yourself
]

{ #category : 'forms' }
OPUmlGeneralizationViewModel >> descriptionVisibility [
	^ nil
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> findParentViewModel [

	^ (self registry viewModelFor: self model specific) packageViewModel
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> icon [ ^ OPUmlIcons generalizationIcon
]

{ #category : 'printing' }
OPUmlGeneralizationViewModel >> modelDisplayStringOn: aStream [

	| specificName generalName |
	specificName := (self model specific ifNotNil: [ :specific | specific name ]) ifNil: [ '?' ].
	generalName := (self model general ifNotNil: [ :general | general name ]) ifNil: [ '?' ].
	aStream nextPutAll: specificName.
	aStream nextPutAll: ' => '.
	aStream nextPutAll: generalName.
	aStream space.
	aStream nextPutAll: '(Generalization)'
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> modelSource [
	"Answer the source model element (specific classifier) of this generalization."

	^ self model ifNotNil: [ :activeModel | activeModel specific ]
]

{ #category : 'accessing' }
OPUmlGeneralizationViewModel >> modelTarget [
	"Answer the target model element (general classifier) of this generalization."

	^ self model ifNotNil: [ :activeModel | activeModel general ]
]

{ #category : 'actions' }
OPUmlGeneralizationViewModel >> openEditorWithApplication: anApplication undoManager: anUndoManager [
	| editor |
	editor := OPUmlGeneralizationEditor new.
	anApplication ifNotNil: [ :app | editor application: app ].
	anUndoManager ifNotNil: [ :mgr | editor undoManager: mgr ].
	editor viewModel: self.
	editor openModal.
	self modelChanged
]

{ #category : 'connecting' }
OPUmlGeneralizationViewModel >> parentContainerModel [
	"Generalization is structurally owned by its specific classifier."

	^ self model specific
]

{ #category : 'registering' }
OPUmlGeneralizationViewModel >> registerModelIn: aParentModel [
	"Restore the generalization into its owning classifier container."

	self
		assert: ((aParentModel respondsTo: #oclIsKindOf:) and: [ aParentModel oclIsKindOf: #Classifier ])
		description: 'Generalization must be contained in a classifier'.

	self model specific: aParentModel.
	aParentModel generalizations addIfNotPresent: self model
]
