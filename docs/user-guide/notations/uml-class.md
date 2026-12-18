# UML Class Editor

The **UML Class Editor** lets you model static object-oriented structures using UML classes, attributes, operations, associations, generalizations, interfaces, enumerations, packages, and custom UML profiles.

![UML Class Editor example showing an interface, classes, and attributes/operations](../images/notation-uml-class.png)

## Palette, Shortcuts, and Quick-Create Adornments

The most frequent UML Class Editor tools have single-key shortcuts when the canvas has focus:

| Tool | Shortcut | Use |
| --- | --- | --- |
| **Class** | `C` | Place a class on the canvas or inside a package; configure `Is Abstract`, `Visibility`, `Stereotype`, and `Comment` in **Properties** (a commented element displays a small comment bubble icon in its bottom-right corner). |
| **Attribute** | `A` | Click a class to add an attribute (type, multiplicity, default value, static, derived, read-only, ordered, unique). |
| **Operation** | `O` | Click a class or interface to add an operation (abstract, static). |
| **Association** | `S` | Connect two classifiers; configure source/target end names, multiplicities, aggregation, navigability, visibility, derived flag, stereotype, or switch direction in **Properties**. |
| **Generalization** | `G` | Draw an inheritance arrow from a subclass to a superclass. |

Additional palette tools include **Enumeration** and **Enumeration Literal**, **Interface** and **Interface Realization**, **Package**, **Package Import**, and **Profile**. When you edit a **Profile**, the palette also provides **Stereotype** and **Extension**. When a profile is applied to a package, its concrete stereotypes appear automatically at the bottom of the palette.

**Quick-create adornments:** Select a class, interface, or enumeration to display small icon buttons next to its border. Click an adornment to quickly add an attribute, operation, literal, association, or generalization without returning to the palette.

## Notation-Specific Tools and Workflows

- **Generalization sets:** Select a **Generalization** (or the owning **Package**) and use the **Generalization Sets** button in **Properties** to create, edit, or delete disjoint/covering generalization sets.
- **Association end labels:** Right-click an association or the diagram canvas and open **Association end labels** to choose **Show all**, **Hide all**, **Hide same as class name**, or **Use diagram-level setting**.
- **UML Profiles and Profile Generator:**
  - Apply existing profiles to a package via **Applied Profiles** in the package's **Properties**.
  - To generate a reusable Pharo profile package from a modeled UML Profile, right-click the **Profile** in the **Project Tree** and click **Generate Profile...**.
- **XMI Import and Export:** Right-click any UML **Package** in the **Project Tree** and choose **Export as XMI...** or **Import from XMI...**.
- **Merging models:** UML Class Editor supports **Project → Merge all models/diagrams** and **Project → Merge with project...** (see [Projects, Models, and Diagrams](../projects-models-diagrams.md)).
- **Git model repository:** Use **Model → Git model repository** to upload or download models with GitHub or GitLab.

For general editing, waypoints, colors, and layouts, see [Working with Diagrams](../working-with-diagrams.md) and [Keyboard and Mouse Shortcuts](../shortcuts.md).

## Built-In Examples

Open an example directly inside OpenPonk, or select **UML Class Editor** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Rich Class](openponk://template/OPUmlClassEditorPlugin/Rich%20Class) — Class with attributes, operations, visibility, and multiplicities.
- [Open Simple Association](openponk://template/OPUmlClassEditorPlugin/Simple%20Association) — Two classes connected by a labeled association.
- [Open Simple Generalization](openponk://template/OPUmlClassEditorPlugin/Simple%20Generalization) — Basic superclass and subclass inheritance.
- [Open Generalization Sets](openponk://template/OPUmlClassEditorPlugin/Generalization%20Sets) — Multiple inheritance grouped with disjoint and complete generalization sets.
- [Open Interfaces](openponk://template/OPUmlClassEditorPlugin/Interfaces) — Interface definition and interface realization.
- [Open Package Architecture](openponk://template/OPUmlClassEditorPlugin/Package%20Architecture) — Packages, nested enumerations, and package imports.
- [Open Security Profile](openponk://template/OPUmlClassEditorPlugin/Security%20Profile) — Custom UML profile with stereotypes and extensions.
