"
I am a unit test class verifying the configuration of OPUmlClassEditorPlugin, including its registered icon, model class, and diagram controller.
"
Class {
	#name : 'OPUmlClassEditorPluginTest',
	#superclass : 'TestCase',
	#instVars : [
		'plugin'
	],
	#category : 'OpenPonk-ClassEditor-Tests-Plugin',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'Plugin'
}

{ #category : 'running' }
OPUmlClassEditorPluginTest >> setUp [
	super setUp.
	plugin := OPUmlClassEditorPlugin new
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testDefaultModelNameDefaultProfilesAndRepositoryName [

	self assert: plugin defaultModelName equals: 'UML Class Diagram'.
	self assertEmpty: OPUmlClassEditorPlugin defaultProfiles.
	self assert: OPUmlClassEditorPlugin repositoryName equals: #'class-editor'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testDiagramControllerClass [

	self assert: plugin diagramControllerClass equals: OPUmlPackageDiagramController
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testExportPackagePassesSanitizedNameFallbackAndSerializerToDialog [

	| capturedBlock capturedFileName capturedExtensions capturedFilterName capturedTitle namedPackage blankPackage exportedXml |
	(OPExportFileDialog stub
		 exportBlock: Any
		 defaultFileName: Any
		 extensions: Any
		 named: Any
		 title: Any) will: [ :exportBlock :defaultFileName :extensions :filterName :dialogTitle |
			capturedBlock := exportBlock.
			capturedFileName := defaultFileName.
			capturedExtensions := extensions.
			capturedFilterName := filterName.
			capturedTitle := dialogTitle ].

	namedPackage := OPUMLPackage new name: 'Order / Model'.
	namedPackage packagedElements add: (OPUMLClass new name: 'Order').
	OPUmlClassEditorPlugin exportPackage: namedPackage.

	self assert: capturedFileName equals: (FileNameSanitizer sanitize: 'Order / Model') , '.xmi'.
	self assert: capturedExtensions equals: #( xmi xml uml ).
	self assert: capturedFilterName equals: 'XMI files'.
	self assert: capturedTitle equals: 'Choose a XMI file to export to'.
	exportedXml := capturedBlock value.
	self assert: (exportedXml includesSubstring: 'Order') description: 'Export block must serialize the package to XMI'.

	blankPackage := OPUMLPackage new name: '   '.
	OPUmlClassEditorPlugin exportPackage: blankPackage.
	self assert: capturedFileName equals: 'export.xmi'.

	OPUmlClassEditorPlugin exportPackage: Object new.
	self assert: capturedFileName equals: 'export.xmi'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testIcon [

	self assert: plugin icon class equals: Form.
	self assert: plugin icon extent equals: OPUmlIcons packageIcon extent.
	self assert: plugin icon bits equals: OPUmlIcons packageIcon bits
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testImportFilePreservesOuterAndInnerProfileApplicationsWhenUnwrappingSinglePackage [

	| rootPackage project projectController profileAppliedCount outerSource innerSource personClass outerOnlyFile bothProfilesFile targetRoot targetInner |
	rootPackage := plugin newModel.
	rootPackage name: 'TargetRoot'.
	project := OPProject named: 'UmlWrappedImportTest'.
	project addModel: rootPackage.
	projectController := OPProjectController forProject: project.
	profileAppliedCount := 0.
	(projectController viewModelRegistry viewModelFor: rootPackage) announcer
		when: OPUmlProfileApplied
		do: [ profileAppliedCount := profileAppliedCount + 1 ]
		for: self.

	outerSource := OPUMLPackage new name: 'OuterWrapper'.
	outerSource profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: ClClockProfileFactory profile;
			 yourself).
	innerSource := OPUMLPackage new name: 'DomainPkg'.
	personClass := OPUMLClass new name: 'Person'.
	personClass applyStereotype: ClClock new.
	innerSource packagedElements add: personClass.
	outerSource packagedElements add: innerSource.

	outerOnlyFile := FileSystem memory root / 'wrapped-outer-profile.xmi'.
	outerOnlyFile writeStreamDo: [ :stream |
		stream nextPutAll: (OPUmlModelWithAltSpecURIsSerializer new serializeModel: outerSource) ].

	[
		OPUmlClassEditorPlugin
			importFile: outerOnlyFile
			intoPackage: rootPackage
			inProjectController: projectController
			workbench: nil ]
		on: InformativeNotification
		do: [ :notification | notification resume ].

	self assertCollection: (rootPackage packagedElements collect: #name) hasSameElements: {
			'Person'.
			OPUmlCommonTypesFactory commonTypesPackageName }.
	self
		assertCollection: (rootPackage profileApplications collect: [ :each | each appliedProfile URI ])
		hasSameElements: { ClClockProfileFactory profile URI }.
	self assert: profileAppliedCount equals: 1.

	innerSource profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: IPIssuesProfileFactory profile;
			 yourself).
	bothProfilesFile := FileSystem memory root / 'wrapped-both-profiles.xmi'.
	bothProfilesFile writeStreamDo: [ :stream |
		stream nextPutAll: (OPUmlModelWithAltSpecURIsSerializer new serializeModel: outerSource) ].

	targetRoot := OPUMLPackage new name: 'FreshTarget'.
	[
		OPUmlClassEditorPlugin
			importFile: bothProfilesFile
			intoPackage: targetRoot
			inProjectController: nil
			workbench: nil ]
		on: InformativeNotification
		do: [ :notification | notification resume ].

	targetInner := targetRoot packagedElements detect: [ :each | each name = 'Person' ].
	self assertCollection: (targetInner appliedStereotypes collect: #umlClassName) hasSameElements: #( #Clock ).
	self assertCollection: (targetRoot profileApplications collect: [ :each | each appliedProfile URI ]) hasSameElements: {
			ClClockProfileFactory profile URI.
			IPIssuesProfileFactory profile URI }
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testImportToPackageImportsDirectAndNestedPackageFromXmi [

	| presenter directSourcePackage nestedRootPackage innerPackage targetPackage memoryFile okAction capturedNotification |
	presenter := StOpenFilePresenter new.
	(StOpenFilePresenter stub newApplication: Any) willReturn: presenter.
	presenter stub open willReturn: nil.
	(UIManager default stub confirm: Any label: Any) willReturn: true.

	targetPackage := OPUMLPackage new name: 'Target'.
	OPUmlClassEditorPlugin importToPackage: targetPackage.
	okAction := presenter instVarNamed: #okAction.
	capturedNotification := nil.

	directSourcePackage := OPUMLPackage new name: 'DirectSource'.
	directSourcePackage packagedElements
		add: (OPUMLClass new name: 'Alpha');
		add: (OPUMLClass new name: 'Beta');
		add: OPUmlCommonTypesFactory new commonTypesPackage.
	memoryFile := FileSystem memory / 'direct.xmi'.
	memoryFile writeStreamDo: [ :stream | stream << (OPUmlModelWithAltSpecURIsSerializer new serializeModel: directSourcePackage) ].

	[ okAction value: memoryFile ]
		on: InformativeNotification
		do: [ :notification | capturedNotification := notification messageText ].

	self assertCollection: (targetPackage packagedElements collect: #name) hasSameElements: {
			'Alpha'.
			'Beta'.
			OPUmlCommonTypesFactory commonTypesPackageName }.
	self
		assert: (capturedNotification includesSubstring: 'direct.xmi')
		description: 'Import must signal an informative notification with the file name'.

	nestedRootPackage := OPUMLPackage new name: 'OuterWrapper'.
	innerPackage := OPUMLPackage new name: 'InnerPackage'.
	innerPackage packagedElements add: (OPUMLClass new name: 'Gamma').
	nestedRootPackage packagedElements add: innerPackage.
	memoryFile := FileSystem memory / 'nested.xmi'.
	memoryFile writeStreamDo: [ :stream | stream << (OPUmlModelWithAltSpecURIsSerializer new serializeModel: nestedRootPackage) ].

	[ okAction value: memoryFile ]
		on: InformativeNotification
		do: [ :notification | capturedNotification := notification messageText ].

	self assertCollection: (targetPackage packagedElements collect: #name) hasSameElements: {
			'Gamma'.
			OPUmlCommonTypesFactory commonTypesPackageName }
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testImportToPackagePreservesCommonTypesCopiesProfilesRefreshesUiAndHandlesErrors [

	| project rootPackage commonTypes openDiagram closedDiagram projectController diagramController mockOpenDialog capturedOkAction openCalled capturedApp confirmAnswers abortMessages refreshedTree profileAppliedCount contentReplacedCount mockProjectTree mockWorkbench sourceWithProfile fileWithProfile sourceReplacement fileReplacement invalidFile alphaClass betaClass createNoteCommand closedNote subPackage oldInner subFile duplicateUriSourcePackage emptyRootWithoutCommonTypes |
	rootPackage := plugin newModel.
	rootPackage name: 'Root'.
	commonTypes := rootPackage nestedPackages detect: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ].
	project := OPProject named: 'UmlImportTest'.
	project addModel: rootPackage.
	openDiagram := OPOpenPonkDiagram forModelElement: rootPackage.
	closedDiagram := OPOpenPonkDiagram forModelElement: rootPackage.
	project addDiagram: openDiagram.
	project addDiagram: closedDiagram.
	projectController := OPProjectController forProject: project.
	diagramController := OPUmlPackageDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController model: rootPackage.
	diagramController diagramElement: openDiagram.
	diagramController canvasPresenter: (OPHeadlessCanvasPresenter new
			 canvas: RSCanvas new;
			 yourself).

	sourceWithProfile := OPUMLPackage new name: 'ImportedProfiled'.
	sourceWithProfile profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: ClClockProfileFactory profile;
			 yourself).
	alphaClass := OPUMLClass new name: 'Alpha'.
	alphaClass applyStereotype: ClClock new.
	sourceWithProfile packagedElements add: alphaClass.
	fileWithProfile := FileSystem memory root / 'uml-import-profiled.xmi'.
	fileWithProfile writeStreamDo: [ :stream |
		stream nextPutAll: (OPUmlModelWithAltSpecURIsSerializer new serializeModel: sourceWithProfile) ].

	sourceReplacement := OPUMLPackage new name: 'ImportedReplacement'.
	sourceReplacement profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: ClClockProfileFactory profile;
			 yourself).
	sourceReplacement packagedElements add: (OPUMLClass new name: 'Beta').
	fileReplacement := FileSystem memory root / 'uml-import-replacement.xmi'.
	fileReplacement writeStreamDo: [ :stream |
		stream nextPutAll: (OPUmlModelWithAltSpecURIsSerializer new serializeModel: sourceReplacement) ].

	invalidFile := FileSystem memory root / 'uml-import-broken.xmi'.
	invalidFile writeStreamDo: [ :stream | stream nextPutAll: '<xmi:XMI><broken' ].

	openCalled := false.
	capturedApp := nil.
	capturedOkAction := nil.
	confirmAnswers := OrderedCollection new.
	abortMessages := OrderedCollection new.
	refreshedTree := 0.
	profileAppliedCount := 0.
	contentReplacedCount := 0.

	mockOpenDialog := Mock new.
	(StOpenFilePresenter stub newApplication: Any) will: [ :app |
			capturedApp := app.
			mockOpenDialog ].
	(mockOpenDialog stub title: Any) willReturn: mockOpenDialog.
	(mockOpenDialog stub extensions: Any named: Any) willReturn: mockOpenDialog.
	(mockOpenDialog stub okAction: Any) will: [ :actionBlock | capturedOkAction := actionBlock ].
	mockOpenDialog stub open will: [ openCalled := true ].
	(UIManager default stub confirm: Any label: Any) will: [ :question :label | confirmAnswers removeFirst ].
	(UIManager default stub abort: Any) will: [ :message | abortMessages add: message ].

	mockProjectTree := Mock new.
	mockProjectTree stub refresh will: [ refreshedTree := refreshedTree + 1 ].
	mockWorkbench := Mock new.
	mockWorkbench stub projectTree willReturn: mockProjectTree.

	(projectController viewModelRegistry viewModelFor: rootPackage) announcer
		when: OPUmlProfileApplied do: [ profileAppliedCount := profileAppliedCount + 1 ] for: self;
		when: OPModelContentReplaced do: [ contentReplacedCount := contentReplacedCount + 1 ] for: self.

	OPUmlClassEditorPlugin importToPackage: rootPackage inProjectController: projectController workbench: mockWorkbench.

	self assert: openCalled description: 'importToPackage:inProjectController:workbench: must open file presenter'.
	self assert: capturedApp identicalTo: OPApplication current.

	"1. Root package with only CommonTypes imports without confirmation, preserves CommonTypes, and copies profiles"
	[ capturedOkAction value: fileWithProfile ]
		on: InformativeNotification
		do: [ :notification | notification resume ].
	self assertCollection: (rootPackage packagedElements collect: #name) hasSameElements: {
			'Alpha'.
			OPUmlCommonTypesFactory commonTypesPackageName }.
	self
		assert: (rootPackage nestedPackages includes: commonTypes)
		description: 'Root CommonTypes package must be preserved when imported XMI omits it'.
	self assert: rootPackage profileApplications size equals: 1.
	self assert: profileAppliedCount equals: 1.
	self assert: contentReplacedCount equals: 1.
	self assert: refreshedTree equals: 1.
	self deny: projectController undoManager canUndo description: 'Import must clear undo history'.

	"2. Malformed XMI aborts cleanly without mutating package"
	capturedOkAction value: invalidFile.
	self assert: abortMessages size equals: 1.
	self
		assert: (abortMessages first includesSubstring: 'Failed to import XMI')
		description: 'Invalid XMI must report failure via UIManager abort:'.
	self assertCollection: (rootPackage packagedElements collect: #name) hasSameElements: {
			'Alpha'.
			OPUmlCommonTypesFactory commonTypesPackageName }.

	"Show Alpha + Note on open diagram, Alpha + Note on closed diagram, and populate undo stack"
	alphaClass := rootPackage packagedElements detect: [ :each | each name = 'Alpha' ].
	diagramController showInDiagramModel: alphaClass.
	createNoteCommand := OPCreateNodeCommand
		                     controllerClass: OPNoteController
		                     parentModel: rootPackage
		                     diagramController: diagramController
		                     position: 20 @ 20.
	projectController undoManager inTransactionLabeled: 'Add note' do: [ projectController undoManager execute: createNoteCommand ].
	OPUmlClassShape in: closedDiagram forModelElement: alphaClass.
	closedNote := OPNote new.
	closedNote owningElement: closedDiagram.

	"3. Non-empty package with declined confirmation leaves everything untouched"
	confirmAnswers add: false.
	capturedOkAction value: fileReplacement.
	self assertCollection: (rootPackage packagedElements collect: #name) hasSameElements: {
			'Alpha'.
			OPUmlCommonTypesFactory commonTypesPackageName }.
	self assert: projectController undoManager canUndo description: 'Declined import must preserve undo history'.

	"4. Confirmed replacement cleans stale shapes/ViewModels, preserves OPNote & CommonTypes, deduplicates profile, clears undo"
	confirmAnswers add: true.
	[ capturedOkAction value: fileReplacement ]
		on: InformativeNotification
		do: [ :notification | notification resume ].
	self assertCollection: (rootPackage packagedElements collect: #name) hasSameElements: {
			'Beta'.
			OPUmlCommonTypesFactory commonTypesPackageName }.
	self assert: rootPackage profileApplications size equals: 1.
	self assert: profileAppliedCount equals: 1.
	self assert: contentReplacedCount equals: 2.
	self assert: refreshedTree equals: 2.
	self assert: diagramController controllers size equals: 1.
	self assert: diagramController controllers anyOne diagramElement isDiagramOnly description: 'OPNote must survive XMI replacement'.
	self assert: closedDiagram ownedElements size equals: 1.
	self assert: closedDiagram ownedElements first identicalTo: closedNote.
	self
		deny: (projectController viewModelRegistry hasViewModelFor: alphaClass)
		description: 'Stale ViewModel for replaced class must be removed'.
	self deny: projectController undoManager canUndo description: 'Confirmed replacement must clear undo history'.

	"Profile deduplication also matches distinct OPUMLProfile instances sharing the same URI"
	duplicateUriSourcePackage := OPUMLPackage new name: 'DupUri'.
	duplicateUriSourcePackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: ClClockProfileFactory new createProfile;
			 yourself).
	self
		deny: (OPUmlClassEditorPlugin mergeProfileApplicationsFrom: duplicateUriSourcePackage into: rootPackage)
		description: 'Distinct profile instance with matching URI must not duplicate an applied profile'.
	self assert: rootPackage profileApplications size equals: 1.

	"Root package without CommonTypes returns nil from preservedCommonTypesFor:replacingWith:"
	emptyRootWithoutCommonTypes := OPUMLPackage new name: 'BareRoot'.
	self
		assert: (OPUmlClassEditorPlugin preservedCommonTypesFor: emptyRootWithoutCommonTypes replacingWith: duplicateUriSourcePackage)
		identicalTo: nil.

	"5. Nested sub-package import cleans only sub-package shapes and preserves outer elements"
	subPackage := OPUMLPackage new name: 'Sub'.
	oldInner := OPUMLClass new name: 'OldInner'.
	subPackage packagedElements add: oldInner.
	rootPackage packagedElements add: subPackage.
	betaClass := rootPackage packagedElements detect: [ :each | each name = 'Beta' ].
	diagramController showInDiagramModel: betaClass.
	diagramController showInDiagramModel: oldInner.

	subFile := FileSystem memory root / 'uml-import-sub.xmi'.
	subFile writeStreamDo: [ :stream |
			stream nextPutAll: (OPUmlModelWithAltSpecURIsSerializer new serializeModel: (OPUMLPackage new
						  name: 'SubSource';
						  packagedElements: { (OPUMLClass new name: 'NewInner') };
						  yourself)) ].
	confirmAnswers add: true.
	[
		OPUmlClassEditorPlugin
			importFile: subFile
			intoPackage: subPackage
			inProjectController: projectController
			workbench: mockWorkbench ]
		on: InformativeNotification
		do: [ :notification | notification resume ].
	self assertCollection: (subPackage packagedElements collect: #name) hasSameElements: #( 'NewInner' ).
	self
		deny: (diagramController controllers anySatisfy: [ :each | each model == oldInner ])
		description: 'Replaced sub-package class must be removed from open diagram'.
	self
		assert: (diagramController controllers anySatisfy: [ :each | each model == betaClass ])
		description: 'Outer sibling class on open diagram must be preserved'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testIsForControllerRejectsWrongControllerClassAndAcceptsNilModel [

	| wrongController diagramController |
	wrongController := OPTestDiagramController new.
	self
		deny: (plugin isForController: wrongController)
		description: 'UML plugin must reject controllers of a different diagram controller class'.

	diagramController := OPUmlPackageDiagramController new.
	self
		assert: (plugin isForController: diagramController)
		description: 'Base UML plugin must accept its diagram controller even before a model is attached'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testMergeModelsEmptyAndSingleModel [

	| singlePackage emptyMerged singleMerged |
	emptyMerged := plugin mergeModels: #(  ).
	self assert: emptyMerged class identicalTo: OPUMLPackage.

	singlePackage := OPUMLPackage new name: 'Solo'.
	singleMerged := plugin mergeModels: { singlePackage }.
	self assert: singleMerged identicalTo: singlePackage
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testMergeModelsPreservesFirstModelAsTargetAndMergesElementsAndProfiles [

	| firstPackage secondPackage thirdPackage classA classB classC profileA profileB merged reversedMerged otherFirst otherSecond |
	firstPackage := OPUMLPackage new name: 'First'.
	secondPackage := OPUMLPackage new name: 'Second'.
	thirdPackage := OPUMLPackage new name: 'Third'.
	classA := OPUMLClass new name: 'ClassA'.
	classB := OPUMLClass new name: 'ClassB'.
	classC := OPUMLClass new name: 'ClassC'.
	firstPackage packagedElements add: classA.
	secondPackage packagedElements add: classB.
	thirdPackage packagedElements add: classC.

	profileA := OPUMLProfile new name: 'ProfileA'.
	profileB := OPUMLProfile new name: 'ProfileB'.
	firstPackage profileApplications add: (OPUMLProfileApplication new appliedProfile: profileA).
	secondPackage profileApplications add: (OPUMLProfileApplication new appliedProfile: profileA).
	secondPackage profileApplications add: (OPUMLProfileApplication new appliedProfile: profileB).
	thirdPackage profileApplications add: (OPUMLProfileApplication new appliedProfile: profileB).

	merged := plugin mergeModels: {
			          firstPackage.
			          secondPackage.
			          thirdPackage.
			          firstPackage }.

	self assert: merged identicalTo: firstPackage.
	self assertCollection: (merged packagedElements collect: #name) hasSameElements: #( 'ClassA' 'ClassB' 'ClassC' ).
	self assertEmpty: secondPackage packagedElements.
	self assertEmpty: thirdPackage packagedElements.
	self assert: classB owner identicalTo: firstPackage.
	self assert: classC owner identicalTo: firstPackage.
	self
		assertCollection: (merged profileApplications collect: [ :each | each appliedProfile name ])
		hasSameElements: #( 'ProfileA' 'ProfileB' ).

	otherFirst := OPUMLPackage new name: 'OtherFirst'.
	otherSecond := OPUMLPackage new name: 'OtherSecond'.
	reversedMerged := plugin mergeModels: {
			                  otherSecond.
			                  otherFirst }.
	self assert: reversedMerged identicalTo: otherSecond
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testModelClass [
	self assert: plugin modelClass equals: OPUMLPackage
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testName [
	self assert: plugin name equals: 'UML Class Editor'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testNewModelContainsCommonTypesPackage [

	| model commonTypesPkg expectedTypeNames foundTypeNames |
	model := plugin newModel.
	commonTypesPkg := model packagedElements
		                  detect: [ :each | (each oclIsKindOf: #Package) and: [ each name = 'CommonTypes' ] ]
		                  ifNone: [ nil ].
	self assert: commonTypesPkg class equals: OPUMLPackage.
	self assert: commonTypesPkg name equals: 'CommonTypes'.
	expectedTypeNames := #( 'Date' 'DateTime' 'DateAndTime' 'Time' 'Timestamp' 'Duration' 'Decimal' 'Float' 'Double' 'Long' 'Number'
	                        'Char' 'Text' 'Clob' 'Byte' 'ByteArray' 'Blob' 'UUID' 'URI' 'URL' 'Email' 'JSON' 'XML' ).
	foundTypeNames := (commonTypesPkg packagedElements select: [ :each | each oclIsKindOf: #DataType ] thenCollect: #name) asSet.
	self assertCollection: foundTypeNames includesAll: expectedTypeNames
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testPluginRegistrySelectsUmlClassEditorPluginForPlainAndCustomProfileModels [

	| plainPackage customProfile customPackage project projectController diagramController |
	plainPackage := plugin newModel.
	self assert: (OPPluginRegistry default pluginFor: plainPackage) class identicalTo: OPUmlClassEditorPlugin.

	project := OPProject named: 'Plain UML Test'.
	project addModel: plainPackage.
	projectController := OPProjectController forProject: project.
	diagramController := OPUmlPackageDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController model: plainPackage.
	self assert: (OPPluginRegistry default pluginForController: diagramController) class identicalTo: OPUmlClassEditorPlugin.

	customProfile := OPUMLProfile new
		                 name: 'CustomProfile';
		                 URI: 'http://example.org/custom';
		                 yourself.
	customPackage := OPUMLPackage new name: 'CustomModel'.
	customPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: customProfile;
			 yourself).
	self assert: (OPPluginRegistry default pluginFor: customPackage) class identicalTo: OPUmlClassEditorPlugin
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testSpecializedPluginDoesNotMatchPlainModelOrUnrelatedNilUriProfile [

	| requiredProfile unrelatedNilUriProfile uriProfile matchingUriProfile specializedClass specializedPlugin plainPackage nilUriPackage matchingPackage matchingUriPackage project projectController diagramController |
	requiredProfile := OPUMLProfile new name: 'RequiredProfile'.
	unrelatedNilUriProfile := OPUMLProfile new name: 'OtherNilUriProfile'.
	uriProfile := OPUMLProfile new
		              name: 'UriProfile';
		              URI: 'http://example.org/specialized';
		              yourself.
	matchingUriProfile := OPUMLProfile new
		                      name: 'UriProfileCopy';
		                      URI: 'http://example.org/specialized';
		                      yourself.

	specializedClass := OPUmlClassEditorPlugin newAnonymousSubclass.
	specializedClass stub defaultProfiles willReturn: { requiredProfile }.
	specializedPlugin := specializedClass new.

	plainPackage := OPUMLPackage new name: 'Plain'.
	self
		deny: (specializedPlugin supportsProfilesOf: plainPackage)
		description: 'Specialized plugin with defaultProfiles must not match a plain package without applied profiles'.

	project := OPProject named: 'Specialized Test'.
	project addModel: plainPackage.
	projectController := OPProjectController forProject: project.
	diagramController := OPUmlPackageDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController model: plainPackage.
	self
		deny: (specializedPlugin isForController: diagramController)
		description: 'Specialized plugin must not claim controller of a plain package'.

	nilUriPackage := OPUMLPackage new name: 'UnrelatedNilUri'.
	nilUriPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: unrelatedNilUriProfile;
			 yourself).
	self
		deny: (specializedPlugin supportsProfilesOf: nilUriPackage)
		description: 'Two distinct profiles with nil URI must not falsely match'.

	matchingPackage := OPUMLPackage new name: 'MatchingByIdentity'.
	matchingPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: requiredProfile;
			 yourself).
	self
		assert: (specializedPlugin supportsProfilesOf: matchingPackage)
		description: 'Specialized plugin must match package applying its default profile by identity'.

	specializedClass stub defaultProfiles willReturn: { uriProfile }.
	matchingUriPackage := OPUMLPackage new name: 'MatchingByUri'.
	matchingUriPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: matchingUriProfile;
			 yourself).
	self
		assert: (specializedPlugin supportsProfilesOf: matchingUriPackage)
		description: 'Specialized plugin must match package applying a profile with the same non-nil URI'
]

{ #category : 'tests' }
OPUmlClassEditorPluginTest >> testSupportsProfilesOfCustomProfileReturnsTrue [

	| customProfile customPackage |
	customProfile := OPUMLProfile new
		                 name: 'CustomProfile';
		                 URI: 'http://example.org/custom';
		                 yourself.
	customPackage := OPUMLPackage new name: 'CustomModel'.
	customPackage profileApplications add: (OPUMLProfileApplication new
			 appliedProfile: customProfile;
			 yourself).
	self
		assert: (plugin supportsProfilesOf: customPackage)
		description: 'Base UML Class Editor plugin must support packages with custom profiles not claimed by specialized plugins'.
	self
		assert: (plugin isPluginFor: customPackage)
		description: 'Base UML Class Editor plugin must be a plugin for packages with custom profiles'
]
