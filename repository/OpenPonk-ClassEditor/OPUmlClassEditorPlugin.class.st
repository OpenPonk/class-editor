"
I am the core plugin for the OpenPonk UML Class Diagram editor. I register the necessary controllers, serializers, layouters, and default profiles (like standard UML primitive types) into the OpenPonk environment.
"
Class {
	#name : 'OPUmlClassEditorPlugin',
	#superclass : 'OPPlugin',
	#category : 'OpenPonk-ClassEditor-Plugin',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Plugin'
}

{ #category : 'accessing' }
OPUmlClassEditorPlugin class >> allStereotypesInProfile: aProfile [

	| stereotypes |
	stereotypes := Set new.
	self collectStereotypesFromProfile: aProfile into: stereotypes visited: IdentitySet new.
	^ stereotypes
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> cleanDiagramsForRoot: aRootModel removingElements: oldElements inProjectController: aProjectController [

	| openDiagrams |
	openDiagrams := IdentitySet new.
	aProjectController controllers
		select: [ :eachDiagramController | eachDiagramController model == aRootModel ]
		thenDo: [ :eachDiagramController |
				| staleController |
				eachDiagramController deselectAll.
				eachDiagramController diagramElement ifExists: [ :activeDiagram | openDiagrams add: activeDiagram ].
				[
					staleController := eachDiagramController controllers
						                   detect: [ :eachController |
						                   eachController diagramElement isDiagramOnly not and: [ oldElements includes: eachController model ] ]
						                   ifNone: [ nil ].
					staleController isNotNil ] whileTrue: [ staleController removeControllerAndDiagramElement ].
				eachDiagramController updateCanvas ].
	(aProjectController project diagramsOf: aRootModel)
		reject: [ :eachDiagram | openDiagrams includes: eachDiagram ]
		thenDo: [ :eachClosedDiagram |
				| staleElement |
				[
					staleElement := eachClosedDiagram allOwnedElements
						                detect: [ :eachElement |
						                eachElement isDiagramOnly not and: [ oldElements includes: eachElement modelElement ] ]
						                ifNone: [ nil ].
					staleElement isNotNil ] whileTrue: [ staleElement remove ] ].
	oldElements do: [ :eachOldElement | aProjectController viewModelRegistry removeViewModelFor: eachOldElement ]
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> collectReplacedElementsIn: aPackage excluding: preservedCommonTypes [

	| replacedElements |
	replacedElements := IdentitySet new.
	aPackage packagedElements do: [ :eachElement |
		eachElement == preservedCommonTypes ifFalse: [
			OPUmlCommonTypesFactory collectAllElementsFrom: eachElement into: replacedElements ] ].
	^ replacedElements
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin class >> collectStereotypesFromProfile: aProfile into: aCollection visited: aVisitedSet [

	(aProfile isNil or: [ aVisitedSet includes: aProfile ]) ifTrue: [ ^ self ].
	aVisitedSet add: aProfile.
	aCollection addAll: aProfile ownedStereotype.
	aProfile nestedPackages
		select: [ :eachPackage | eachPackage oclIsKindOf: #Profile ]
		thenDo: [ :eachSubProfile | self collectStereotypesFromProfile: eachSubProfile into: aCollection visited: aVisitedSet ]
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin class >> defaultProfiles [
	^ {}
]

{ #category : 'exporting' }
OPUmlClassEditorPlugin class >> exportPackage: aPackage [
	| baseName |
	baseName := (aPackage respondsTo: #name)
		ifTrue: [ aPackage name ]
		ifFalse: [ nil ].
	(baseName isNil or: [ baseName trimBoth isEmpty ]) ifTrue: [ baseName := 'export' ].
	OPExportFileDialog
		exportBlock: [ OPUmlModelWithAltSpecURIsSerializer new serializeModel: aPackage ]
		defaultFileName: (FileNameSanitizer sanitize: baseName trimBoth) , '.xmi'
		extensions: #( xmi xml uml )
		named: 'XMI files'
		title: 'Choose a XMI file to export to'
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> hasUserElementsInPackage: aPackage [

	^ aPackage packagedElements anySatisfy: [ :each |
		  ((each oclIsKindOf: #Package) and: [ each name = OPUmlCommonTypesFactory commonTypesPackageName ]) not ]
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> importFile: aFile intoPackage: aPackage inProjectController: aProjectController workbench: aWorkbench [

	| outerModel importedModel preservedCommonTypes oldElements newPackagedElements profilesChanged innerProfilesChanged rootModel |
	importedModel := [ OPUMLXMIReader read: aFile contents ]
		                 on: Error
		                 do: [ :error |
				                 UIManager default abort: 'Failed to import XMI: ' , error messageText.
				                 ^ self ].
	outerModel := importedModel.
	(importedModel packagedElements size = 1 and: [ importedModel packagedElements first oclIsKindOf: #Package ]) ifTrue: [
		importedModel := importedModel packagedElements first ].
	((self hasUserElementsInPackage: aPackage) and: [
		 (UIManager default confirm: 'Importing XMI will replace the current package''s contents. Continue?' label: 'Import from XMI')
			 not ]) ifTrue: [ ^ self ].
	preservedCommonTypes := self preservedCommonTypesFor: aPackage replacingWith: importedModel.
	oldElements := self collectReplacedElementsIn: aPackage excluding: preservedCommonTypes.
	newPackagedElements := OrderedCollection withAll: importedModel packagedElements copy.
	preservedCommonTypes ifNotNil: [ newPackagedElements add: preservedCommonTypes ].
	aPackage packagedElements: newPackagedElements.
	profilesChanged := self mergeProfileApplicationsFrom: outerModel into: aPackage.
	importedModel == outerModel ifFalse: [
			innerProfilesChanged := self mergeProfileApplicationsFrom: importedModel into: aPackage.
			profilesChanged := profilesChanged or: [ innerProfilesChanged ] ].
	aProjectController ifNotNil: [
			rootModel := aPackage.
			[ rootModel owner isNotNil ] whileTrue: [ rootModel := rootModel owner ].
			self cleanDiagramsForRoot: rootModel removingElements: oldElements inProjectController: aProjectController.
			self
				notifyImportIntoPackage: aPackage
				rootModel: rootModel
				profilesChanged: profilesChanged
				inProjectController: aProjectController.
			aWorkbench ifNotNil: [ :activeWorkbench | activeWorkbench projectTree refresh ].
			aProjectController undoManager clear ].
	InformativeNotification signal: 'Imported from ' , aFile fullName
]

{ #category : 'toolbar' }
OPUmlClassEditorPlugin class >> importToPackage: aPackage [

	self importToPackage: aPackage inProjectController: nil workbench: nil
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> importToPackage: aPackage inProjectController: aProjectController workbench: aWorkbench [

	(StOpenFilePresenter newApplication: OPApplication current)
		title: 'Choose a XMI export of UML model';
		okAction: [ :file |
				self
					importFile: file
					intoPackage: aPackage
					inProjectController: aProjectController
					workbench: aWorkbench ];
		extensions: #( xmi xml uml ) named: 'XMI files';
		open
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> mergeProfileApplicationsFrom: aSourcePackage into: aTargetPackage [

	| profilesChanged |
	profilesChanged := false.
	aSourcePackage profileApplications do: [ :eachApplication |
			eachApplication appliedProfile ifNotNil: [ :appliedProfile |
					| alreadyApplied |
					alreadyApplied := aTargetPackage profileApplications anySatisfy: [ :existing |
							                  existing appliedProfile isNotNil and: [
									                  existing appliedProfile == appliedProfile or: [
										                  existing appliedProfile URI isNotNil and: [ existing appliedProfile URI = appliedProfile URI ] ] ] ].
					alreadyApplied ifFalse: [
							aTargetPackage profileApplications add: (OPUMLProfileApplication new
									 appliedProfile: appliedProfile;
									 yourself).
							profilesChanged := true ] ] ].
	^ profilesChanged
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> notifyImportIntoPackage: aPackage rootModel: aRootModel profilesChanged: profilesChanged inProjectController: aProjectController [

	| rootViewModel |
	rootViewModel := aProjectController viewModelRegistry viewModelFor: aRootModel.
	profilesChanged ifTrue: [
			rootViewModel announcer announce: OPUmlProfileApplied new.
			rootViewModel announcer announce: OPElementFormNeedsRebuild new ].
	rootViewModel announcer announce: (OPModelContentReplaced model: aPackage).
	rootViewModel modelChanged
]

{ #category : 'importing' }
OPUmlClassEditorPlugin class >> preservedCommonTypesFor: aPackage replacingWith: importedModel [

	aPackage owner ifNotNil: [ ^ nil ].
	(importedModel nestedPackages anySatisfy: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ]) ifTrue: [
		^ nil ].
	^ aPackage nestedPackages detect: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ] ifNone: [ nil ]
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin class >> repositoryName [
	^ #'class-editor'
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> defaultModelName [

	^ 'UML Class Diagram'
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> defaultProfiles [
	^ self class defaultProfiles
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> diagramControllerClass [
	^ OPUmlPackageDiagramController
]

{ #category : 'templates' }
OPUmlClassEditorPlugin >> exampleProjectTemplates [
	"Answers example project templates for UML class diagrams."

	^ {
		  (OPProjectTemplate
			   named: 'Generalization Sets'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleGeneralizationSets ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Rich Class'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleRichClass ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Simple Association'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleSimpleAssociation ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Simple Generalization'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleSimpleGeneralization ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Interfaces'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleInterfaces ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Package Architecture'
			   icon: self icon
			   modelFactory: [ OPUmlExamples examplePackageArchitecture ]
			   isExample: true).
		  (OPProjectTemplate
			   named: 'Security Profile'
			   icon: self icon
			   modelFactory: [ OPUmlExamples exampleSecurityProfile ]
			   isExample: true) }
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> icon [
	^ OPUmlIcons packageIcon
]

{ #category : 'testing' }
OPUmlClassEditorPlugin >> isForController: aDiagramController [

	(super isForController: aDiagramController) ifFalse: [ ^ false ].
	^ self supportsProfilesOf: aDiagramController model
]

{ #category : 'testing' }
OPUmlClassEditorPlugin >> isPluginFor: aModel [

	^ ({ 
		   self modelClass.
		   OPUMLProfile } includes: aModel class) and: [ 
		  self supportsProfilesOf: aModel ]
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> layouterClass [
	^ OPUmlLayouter
]

{ #category : 'model updates' }
OPUmlClassEditorPlugin >> mergeModels: aModelsCollection [

	| models targetModel otherModels |
	models := OrderedCollection new.
	aModelsCollection do: [ :eachModel | models addIfNotPresent: eachModel ].
	models ifEmpty: [ ^ OPUMLPackage new ].
	models size = 1 ifTrue: [ ^ models first ].
	targetModel := models first.
	otherModels := models copyWithoutFirst.
	(otherModels flatCollect: [ :eachModel | eachModel profileApplications ])
		reject: [ :eachProfileApplication |
				eachProfileApplication appliedProfile isNil or: [
						targetModel profileApplications anySatisfy: [ :anyTargetProfileApplication |
								anyTargetProfileApplication appliedProfile isNotNil and: [
									anyTargetProfileApplication appliedProfile name = eachProfileApplication appliedProfile name ] ] ] ]
		thenDo: [ :eachProfileApplication |
				targetModel profileApplications add: (OPUMLProfileApplication new
						 uuid: eachProfileApplication uuid;
						 appliedProfile: eachProfileApplication appliedProfile) ].
	otherModels do: [ :eachModel | targetModel packagedElements addAll: eachModel packagedElements copy ].
	^ targetModel
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> modelClass [
	^ OPUMLPackage
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> modelSerializerClass [
	^ OPUmlModelWithAltSpecURIsSerializer
]

{ #category : 'accessing' }
OPUmlClassEditorPlugin >> name [
	^ 'UML Class Editor'
]

{ #category : 'instance creation' }
OPUmlClassEditorPlugin >> newModel [
	| model |
	model := super newModel.
	model packagedElements add: OPUmlCommonTypesFactory new commonTypesPackage.
	^ model
]

{ #category : 'testing' }
OPUmlClassEditorPlugin >> supportsHidingElements [
	^ true
]

{ #category : 'testing' }
OPUmlClassEditorPlugin >> supportsMergingModels [
	^ true
]

{ #category : 'testing' }
OPUmlClassEditorPlugin >> supportsProfilesOf: aModel [

	| appliedProfiles pluginClassesWithProfileCounts |
	appliedProfiles := aModel
		                   ifNil: [ #(  ) ]
		                   ifNotNil: [ aModel profileApplications collect: #appliedProfile thenSelect: #isNotNil ].
	(appliedProfiles isEmpty and: [ self defaultProfiles isEmpty ]) ifTrue: [ ^ true ].
	pluginClassesWithProfileCounts := (self class withAllSubclasses
		                                   reject: [ :eachPluginClass |
		                                   eachPluginClass ~= self class and: [
			                                   eachPluginClass isAbstract or: [ eachPluginClass isTestingOnly ] ] ]
		                                   thenCollect: [ :eachPluginClass |
				                                   eachPluginClass -> (eachPluginClass defaultProfiles count: [ :eachDefaultProfile |
						                                    appliedProfiles anySatisfy: [ :eachAppliedProfile |
								                                    eachDefaultProfile == eachAppliedProfile or: [
									                                    eachDefaultProfile URI isNotNil and: [
										                                    eachDefaultProfile URI = eachAppliedProfile URI ] ] ] ]) ]) sorted: [ :a :b |
		                                  a value > b value ].
	^ (pluginClassesWithProfileCounts first value isZero and: [ self defaultProfiles isEmpty ]) or: [
		  pluginClassesWithProfileCounts first value > 0 and: [ pluginClassesWithProfileCounts first key = self class ] ]
]
