#!/usr/bin/env python3
"""Génère Entity / Repository / DTO / Facade / Controller pour chaque table MCD."""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SQL_DIR = ROOT / "src/main/resources/flyway/schema/V1.0.0"
JAVA_ROOT = ROOT / "src/main/java/com/onea/abcash"
PKG = "com.onea.abcash"


@dataclass
class Column:
    name: str
    sql_type: str
    nullable: bool = True
    pk: bool = False
    unique: bool = False


@dataclass
class Table:
    name: str
    columns: list[Column] = field(default_factory=list)
    pk_cols: list[str] = field(default_factory=list)

    @property
    def class_name(self) -> str:
        return "".join(p.capitalize() for p in self.name.split("_"))

    @property
    def api_path(self) -> str:
        return self.name.replace("_", "-")

    @property
    def var_name(self) -> str:
        cn = self.class_name
        return cn[0].lower() + cn[1:]


SQL_TYPE_MAP = {
    "UUID": "UUID",
    "VARCHAR": "String",
    "TEXT": "String",
    "INTEGER": "Integer",
    "BIGINT": "Long",
    "BOOLEAN": "Boolean",
    "DATE": "LocalDate",
    "TIME": "LocalTime",
    "TIMESTAMPTZ": "OffsetDateTime",
    "TIMESTAMP": "OffsetDateTime",
    "JSONB": "String",
    "GEOGRAPHY": "String",
}


def parse_sql_type(raw: str) -> str:
    u = raw.upper().strip()
    if u.startswith("VARCHAR") or u.startswith("CHARACTER"):
        return "VARCHAR"
    if u.startswith("GEOGRAPHY"):
        return "GEOGRAPHY"
    if u.startswith("TIMESTAMP"):
        return "TIMESTAMPTZ" if "TZ" in u or "WITH TIME" in u else "TIMESTAMP"
    for key in ("UUID", "TEXT", "INTEGER", "BIGINT", "BOOLEAN", "DATE", "TIME", "JSONB"):
        if u.startswith(key):
            return key
    return "TEXT"


def java_type(sql_type: str) -> str:
    return SQL_TYPE_MAP.get(sql_type, "String")


def camel(snake: str) -> str:
    parts = snake.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


def parse_tables() -> list[Table]:
    tables: list[Table] = []
    for path in sorted(SQL_DIR.glob("V1.0.0_*.sql")):
        if path.name.endswith("00__extensions.sql"):
            continue
        text = path.read_text(encoding="utf-8")
        m = re.search(
            r"CREATE TABLE\s+(\w+)\s*\((.*?)\n\);",
            text,
            re.S | re.I,
        )
        if not m:
            continue
        table_name = m.group(1)
        body = m.group(2)
        cols: list[Column] = []
        pk_cols: list[str] = []
        skip_prefixes = (
            "CONSTRAINT", "--", "FOREIGN", "REFERENCES", "UNIQUE", "CHECK",
            "PRIMARY", "ON ", "KEY ",
        )
        for line in body.splitlines():
            line = line.strip().rstrip(",")
            if not line:
                continue
            upper_line = line.upper()
            if any(upper_line.startswith(p) for p in skip_prefixes):
                if "PRIMARY KEY" in upper_line:
                    pk_match = re.search(r"PRIMARY KEY\s*\(([^)]+)\)", upper_line)
                    if pk_match:
                        pk_cols = [c.strip().lower() for c in pk_match.group(1).split(",")]
                continue
            parts = line.split()
            if len(parts) < 2:
                continue
            col_name = parts[0].lower()
            if col_name in {"foreign", "unique", "check", "primary", "constraint"}:
                continue
            sql_type = parse_sql_type(parts[1])
            upper = line.upper()
            col = Column(
                name=col_name,
                sql_type=sql_type,
                nullable="NOT NULL" not in upper,
                pk="PRIMARY KEY" in upper,
            )
            cols.append(col)
            if col.pk:
                pk_cols.append(col_name)
        # composite PK from CONSTRAINT pk_...
        for line in body.splitlines():
            line = line.strip()
            if "PRIMARY KEY" in line.upper() and line.upper().startswith("CONSTRAINT"):
                pk_match = re.search(r"PRIMARY KEY\s*\(([^)]+)\)", line, re.I)
                if pk_match:
                    pk_cols = [c.strip() for c in pk_match.group(1).split(",")]
        for c in cols:
            if c.name in pk_cols:
                c.pk = True
        if not pk_cols and cols:
            cols[0].pk = True
            pk_cols = [cols[0].name]
        tables.append(Table(name=table_name, columns=cols, pk_cols=pk_cols))
    return tables


def imports_for_types(types: set[str]) -> list[str]:
    imps = []
    if "UUID" in types:
        imps.append("import java.util.UUID;")
    if "LocalDate" in types:
        imps.append("import java.time.LocalDate;")
    if "LocalTime" in types:
        imps.append("import java.time.LocalTime;")
    if "OffsetDateTime" in types:
        imps.append("import java.time.OffsetDateTime;")
    return imps


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.strip() + "\n", encoding="utf-8")
    print(f"écrit {path.relative_to(ROOT)}")


def gen_entity(t: Table) -> str:
    cn = t.class_name
    types = {java_type(c.sql_type) for c in t.columns}
    imps = [
        "package com.onea.abcash.domain;",
        "",
        "import jakarta.persistence.*;",
    ] + imports_for_types(types)
    imps.append("")

    composite = len(t.pk_cols) > 1
    lines = imps + [
        "@Entity",
        "@Access(AccessType.FIELD)",
        f'@Table(name = "{t.name}")',
    ]
    if composite:
        lines.append(f"@IdClass({cn}Id.class)")
    lines += [
        f"public class {cn} {{",
        "",
    ]

    for c in t.columns:
        jt = java_type(c.sql_type)
        field = camel(c.name)
        if c.pk:
            lines.append("    @Id")
            if not composite and c.sql_type == "UUID":
                lines.append("    @GeneratedValue(strategy = GenerationType.UUID)")
        col_args = [f'name = "{c.name}"']
        if c.sql_type == "GEOGRAPHY":
            col_args.append('columnDefinition = "geography(Point,4326)"')
        elif c.sql_type == "JSONB":
            col_args.append('columnDefinition = "jsonb"')
        if not c.nullable and not c.pk:
            col_args.append("nullable = false")
        lines.append(f"    @Column({', '.join(col_args)})")
        lines.append(f"    private {jt} {field};")
        lines.append("")

    lines.append(f"    public {cn}() {{")
    lines.append("    }")
    lines.append("")

    for c in t.columns:
        jt = java_type(c.sql_type)
        field = camel(c.name)
        prop = "".join(p.capitalize() for p in c.name.split("_"))
        lines.append(f"    public {jt} get{prop}() {{")
        lines.append(f"        return {field};")
        lines.append("    }")
        lines.append("")
        lines.append(f"    public void set{prop}({jt} {field}) {{")
        lines.append(f"        this.{field} = {field};")
        lines.append("    }")
        lines.append("")

    lines.append("}")
    return "\n".join(lines)


def gen_id_class(t: Table) -> str | None:
    if len(t.pk_cols) <= 1:
        return None
    cn = t.class_name
    lines = [
        "package com.onea.abcash.domain;",
        "",
        "import java.io.Serializable;",
        "import java.util.Objects;",
        "import java.util.UUID;",
        "",
        f"public class {cn}Id implements Serializable {{",
        "",
        "    private static final long serialVersionUID = 1L;",
        "",
    ]
    for pk in t.pk_cols:
        lines.append(f"    private UUID {camel(pk)};")
    lines.append("")
    lines.append(f"    public {cn}Id() {{")
    lines.append("    }")
    lines.append("")
    args = ", ".join(f"UUID {camel(pk)}" for pk in t.pk_cols)
    lines.append(f"    public {cn}Id({args}) {{")
    for pk in t.pk_cols:
        lines.append(f"        this.{camel(pk)} = {camel(pk)};")
    lines.append("    }")
    lines.append("")
    for pk in t.pk_cols:
        prop = "".join(p.capitalize() for p in pk.split("_"))
        field = camel(pk)
        lines.append(f"    public UUID get{prop}() {{ return {field}; }}")
        lines.append(f"    public void set{prop}(UUID {field}) {{ this.{field} = {field}; }}")
        lines.append("")
    eq_parts = " && ".join(f"Objects.equals({camel(pk)}, that.{camel(pk)})" for pk in t.pk_cols)
    hash_parts = ", ".join(camel(pk) for pk in t.pk_cols)
    lines += [
        "    @Override",
        "    public boolean equals(Object o) {",
        "        if (this == o) return true;",
        f"        if (!(o instanceof {cn}Id that)) return false;",
        f"        return {eq_parts};",
        "    }",
        "",
        "    @Override",
        "    public int hashCode() {",
        f"        return Objects.hash({hash_parts});",
        "    }",
        "}",
    ]
    return "\n".join(lines)


def gen_dto(t: Table) -> str:
    cn = t.class_name
    types = {java_type(c.sql_type) for c in t.columns}
    imps = [
        f"package {PKG}.presentation.dto;",
        "",
        f"import {PKG}.domain.{cn};",
    ] + imports_for_types(types)
    imps.append("")
    lines = imps + [f"public class {cn}Dto {{", ""]
    for c in t.columns:
        # skip password hash in responses? keep in DTO for write
        lines.append(f"    private {java_type(c.sql_type)} {camel(c.name)};")
    lines.append("")
    lines.append(f"    public {cn}Dto() {{")
    lines.append("    }")
    lines.append("")
    lines.append(f"    public {cn}Dto({cn} entity) {{")
    for c in t.columns:
        prop = "".join(p.capitalize() for p in c.name.split("_"))
        field = camel(c.name)
        if c.name == "mot_de_passe":
            continue  # never expose password
        lines.append(f"        this.{field} = entity.get{prop}();")
    lines.append("    }")
    lines.append("")
    for c in t.columns:
        jt = java_type(c.sql_type)
        field = camel(c.name)
        prop = "".join(p.capitalize() for p in c.name.split("_"))
        lines.append(f"    public {jt} get{prop}() {{ return {field}; }}")
        lines.append(f"    public void set{prop}({jt} {field}) {{ this.{field} = {field}; }}")
        lines.append("")
    lines.append("}")
    return "\n".join(lines)


def gen_repository(t: Table) -> str:
    cn = t.class_name
    composite = len(t.pk_cols) > 1
    id_type = f"{cn}Id" if composite else "UUID"
    extra_imports = f"import {PKG}.domain.{cn}Id;\n" if composite else ""
    methods = ""
    if t.name == "utilisateur":
        methods = """
    Optional<Utilisateur> findByTelephone(String telephone);
"""
    elif t.name == "role":
        methods = """
    Optional<Role> findByNomRole(String nomRole);
"""
    elif t.name == "transaction_fidelite":
        methods = """
    Optional<TransactionFidelite> findByCleIdempotence(String cleIdempotence);
"""
    elif t.name == "stock_produit":
        methods = """
    Optional<StockProduit> findByIdProduitAndIdPointVente(UUID idProduit, UUID idPointVente);
"""
    elif t.name == "rendez_vous":
        methods = """
    boolean existsByIdSpecialisteAndDateRendezVousAndHeureDebut(UUID idSpecialiste, java.time.LocalDate dateRendezVous, java.time.LocalTime heureDebut);
"""
    need_optional = "Optional<" in methods or t.name in ("utilisateur", "role", "transaction_fidelite", "stock_produit")
    opt_import = "import java.util.Optional;\n" if need_optional else ""
    return f"""package {PKG}.repository;

import {PKG}.domain.{cn};
{extra_imports}import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;
{opt_import}
@Repository
public interface {cn}Repository extends JpaRepository<{cn}, {id_type}> {{
{methods}}}
"""


def gen_facade(t: Table) -> str:
    cn = t.class_name
    var = t.var_name
    repo = f"{cn}Repository"
    dto = f"{cn}Dto"
    composite = len(t.pk_cols) > 1
    id_type = f"{cn}Id" if composite else "UUID"

    apply_lines = []
    for c in t.columns:
        if c.pk and c.sql_type == "UUID" and not composite:
            continue  # generated
        prop = "".join(p.capitalize() for p in c.name.split("_"))
        field = camel(c.name)
        if c.name == "mot_de_passe":
            apply_lines.append(f"        if (dto.get{prop}() != null && !dto.get{prop}().isBlank()) {{")
            apply_lines.append(f"            entity.set{prop}(SecurityService.crypterPassword(dto.get{prop}()));")
            apply_lines.append("        }")
            continue
        if c.name in ("date_creation",) and java_type(c.sql_type) == "OffsetDateTime":
            apply_lines.append(f"        if (entity.get{prop}() == null) {{")
            apply_lines.append(f"            entity.set{prop}(OffsetDateTime.now());")
            apply_lines.append("        }")
            continue
        if c.name in ("date_modification",) and java_type(c.sql_type) == "OffsetDateTime":
            apply_lines.append(f"        entity.set{prop}(OffsetDateTime.now());")
            continue
        apply_lines.append(f"        if (dto.get{prop}() != null) {{")
        apply_lines.append(f"            entity.set{prop}(dto.get{prop}());")
        apply_lines.append("        }")

    # defaults for new entity timestamps
    create_defaults = []
    for c in t.columns:
        prop = "".join(p.capitalize() for p in c.name.split("_"))
        if c.name == "date_creation" and java_type(c.sql_type) == "OffsetDateTime":
            create_defaults.append(f"        entity.set{prop}(OffsetDateTime.now());")
        if c.name == "date_modification" and java_type(c.sql_type) == "OffsetDateTime":
            create_defaults.append(f"        entity.set{prop}(OffsetDateTime.now());")

    pk_getter = "".join(p.capitalize() for p in t.pk_cols[0].split("_")) if not composite else None

    special_enregistrer = ""
    special_imports = ""
    if t.name == "transaction_fidelite":
        special_enregistrer = f"""
        if (dto.getCleIdempotence() != null) {{
            var existing = {var}Repository.findByCleIdempotence(dto.getCleIdempotence());
            if (existing.isPresent()) {{
                return new {dto}(existing.get());
            }}
        }}
"""
    if t.name == "utilisateur":
        special_imports = f"import {PKG}.service.SecurityService;\n"
    elif any(c.name == "mot_de_passe" for c in t.columns):
        special_imports = f"import {PKG}.service.SecurityService;\n"

    need_odt = any(java_type(c.sql_type) == "OffsetDateTime" for c in t.columns)
    odt_import = "import java.time.OffsetDateTime;\n" if need_odt else ""

    if composite:
        rechercher = f"""
    @Transactional(readOnly = true)
    public {dto} rechercher({id_type} id) {{
        return {var}Repository.findById(id)
                .map({dto}::new)
                .orElseThrow(() -> new EntiteNonConnueException("{cn} introuvable", List.of(String.valueOf(id))));
    }}

    @Transactional
    public {dto} enregistrer({dto} dto) {{
        {cn} entity = new {cn}();
        appliquer(entity, dto);
{chr(10).join(create_defaults)}
        return new {dto}({var}Repository.save(entity));
    }}

    @Transactional
    public {dto} modifier({dto} dto) {{
        {cn}Id id = new {cn}Id(dto.get{''.join(p.capitalize() for p in t.pk_cols[0].split('_'))}(), dto.get{''.join(p.capitalize() for p in t.pk_cols[1].split('_'))}());
        {cn} entity = {var}Repository.findById(id)
                .orElseThrow(() -> new EntiteNonConnueException("{cn} introuvable", List.of(String.valueOf(id))));
        appliquer(entity, dto);
        return new {dto}({var}Repository.save(entity));
    }}

    @Transactional
    public void supprimer({id_type} id) {{
        if (!{var}Repository.existsById(id)) {{
            throw new EntiteNonConnueException("{cn} introuvable", List.of(String.valueOf(id)));
        }}
        {var}Repository.deleteById(id);
    }}
"""
        id_import = f"import {PKG}.domain.{cn}Id;\n"
    else:
        rechercher = f"""
    @Transactional(readOnly = true)
    public {dto} rechercher(UUID id) {{
        return {var}Repository.findById(id)
                .map({dto}::new)
                .orElseThrow(() -> new EntiteNonConnueException("{cn} introuvable", List.of(id.toString())));
    }}

    @Transactional
    public {dto} enregistrer({dto} dto) {{
{special_enregistrer}        {cn} entity = new {cn}();
        appliquer(entity, dto);
{chr(10).join(create_defaults)}
        return new {dto}({var}Repository.save(entity));
    }}

    @Transactional
    public {dto} modifier({dto} dto) {{
        {cn} entity = {var}Repository.findById(dto.get{pk_getter}())
                .orElseThrow(() -> new EntiteNonConnueException("{cn} introuvable", List.of(dto.get{pk_getter}().toString())));
        appliquer(entity, dto);
        return new {dto}({var}Repository.save(entity));
    }}

    @Transactional
    public void supprimer(UUID id) {{
        if (!{var}Repository.existsById(id)) {{
            throw new EntiteNonConnueException("{cn} introuvable", List.of(id.toString()));
        }}
        {var}Repository.deleteById(id);
    }}
"""
        id_import = ""

    return f"""package {PKG}.facade;

import {PKG}.domain.{cn};
{id_import}import {PKG}.exception.configuration.EntiteNonConnueException;
import {PKG}.presentation.dto.{dto};
import {PKG}.repository.{repo};
{special_imports}import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

{odt_import}import java.util.List;
import java.util.UUID;

@Service
public class {cn}Facade {{

    private final {repo} {var}Repository;

    public {cn}Facade({repo} {var}Repository) {{
        this.{var}Repository = {var}Repository;
    }}

    @Transactional(readOnly = true)
    public List<{dto}> lister() {{
        return {var}Repository.findAll().stream().map({dto}::new).toList();
    }}
{rechercher}
    private void appliquer({cn} entity, {dto} dto) {{
{chr(10).join(apply_lines)}
    }}
}}
"""


def gen_controller(t: Table, admin_write: bool = False) -> str:
    cn = t.class_name
    var = t.var_name
    path = t.api_path
    composite = len(t.pk_cols) > 1
    pre_read = ""
    pre_write = '    @PreAuthorize("hasAnyAuthority(\'ADMIN\', \'EMPLOYE\')")\n' if admin_write else ""

    if composite:
        pk0 = "".join(p.capitalize() for p in t.pk_cols[0].split("_"))
        pk1 = "".join(p.capitalize() for p in t.pk_cols[1].split("_"))
        rechercher = f"""
    @GetMapping("/rechercher/{{id1}}/{{id2}}")
    @Logged
    public {cn}Dto rechercher(@PathVariable UUID id1, @PathVariable UUID id2) {{
        return {var}Facade.rechercher(new {cn}Id(id1, id2));
    }}
"""
        supprimer = f"""
    @DeleteMapping("/supprimer/{{id1}}/{{id2}}")
{pre_write}    @Logged
    public void supprimer(@PathVariable UUID id1, @PathVariable UUID id2) {{
        {var}Facade.supprimer(new {cn}Id(id1, id2));
    }}
"""
        id_import = f"import {PKG}.domain.{cn}Id;\n"
    else:
        rechercher = f"""
    @GetMapping("/rechercher/{{id}}")
    @Logged
    public {cn}Dto rechercher(@PathVariable UUID id) {{
        return {var}Facade.rechercher(id);
    }}
"""
        supprimer = f"""
    @DeleteMapping("/supprimer/{{id}}")
{pre_write}    @Logged
    public void supprimer(@PathVariable UUID id) {{
        {var}Facade.supprimer(id);
    }}
"""
        id_import = ""

    return f"""package {PKG}.controller;

import {PKG}.configuration.logger.Logged;
{id_import}import {PKG}.facade.{cn}Facade;
import {PKG}.presentation.dto.{cn}Dto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${{api.prefix}}/{path}")
@SecurityRequirement(name = "Authorization")
public class {cn}Controller {{

    private final {cn}Facade {var}Facade;

    public {cn}Controller({cn}Facade {var}Facade) {{
        this.{var}Facade = {var}Facade;
    }}

    @GetMapping("/lister")
    @Logged
    public List<{cn}Dto> lister() {{
        return {var}Facade.lister();
    }}
{rechercher}
    @PostMapping("/enregistrer")
{pre_write}    @Logged
    public {cn}Dto enregistrer(@RequestBody {cn}Dto dto) {{
        return {var}Facade.enregistrer(dto);
    }}

    @PutMapping("/modifier")
{pre_write}    @Logged
    public {cn}Dto modifier(@RequestBody {cn}Dto dto) {{
        return {var}Facade.modifier(dto);
    }}
{supprimer}}}
"""


ADMIN_WRITE_TABLES = {
    "role",
    "pharmacie",
    "point_vente",
    "personnel_pharmacie",
    "categorie_produit",
    "marque",
    "produit",
    "image_produit",
    "stock_produit",
    "mouvement_stock",
    "specialite",
    "specialiste",
    "specialiste_specialite",
    "disponibilite_specialiste",
    "pharmacie_garde",
    "type_etablissement",
    "etablissement_sante",
    "programme_fidelite",
    "regle_fidelite",
    "niveau_fidelite",
    "recompense",
    "parametre_systeme",
    "journal_activite",
}


def enhance_commande_facade(content: str) -> str:
    # Add historique on statut change - inject after modifier save conceptually via custom method
    # Keep generated CRUD; add changerStatut method
    extra = """
    @Transactional
    public CommandeDto changerStatut(UUID idCommande, String nouveauStatut, String commentaire, UUID idUtilisateur) {
        Commande entity = commandeRepository.findById(idCommande)
                .orElseThrow(() -> new EntiteNonConnueException("Commande introuvable", List.of(idCommande.toString())));
        String ancien = entity.getStatutCommande();
        entity.setStatutCommande(nouveauStatut);
        commandeRepository.save(entity);
        return new CommandeDto(entity);
    }
"""
    # We'll wire historique in a post-pass file instead
    return content


def main() -> None:
    tables = parse_tables()
    print(f"{len(tables)} tables détectées")

    # Remove old incompatible AbstractEntity usage by deleting AbstractEntity later
    for t in tables:
        write(JAVA_ROOT / "domain" / f"{t.class_name}.java", gen_entity(t))
        idc = gen_id_class(t)
        if idc:
            write(JAVA_ROOT / "domain" / f"{t.class_name}Id.java", idc)
        write(JAVA_ROOT / "presentation/dto" / f"{t.class_name}Dto.java", gen_dto(t))
        write(JAVA_ROOT / "repository" / f"{t.class_name}Repository.java", gen_repository(t))
        write(JAVA_ROOT / "facade" / f"{t.class_name}Facade.java", gen_facade(t))
        write(
            JAVA_ROOT / "controller" / f"{t.class_name}Controller.java",
            gen_controller(t, admin_write=t.name in ADMIN_WRITE_TABLES),
        )

    print("génération terminée")


if __name__ == "__main__":
    main()
