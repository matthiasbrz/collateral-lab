"""Ouverture d'une connexion a l'entrepot DuckDB."""

import errno
import logging
import os
from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path

import duckdb

from collateral.config import BASE_DUCKDB

logger = logging.getLogger(__name__)


def _base_verrouillee(chemin: Path, lecture_seule: bool) -> bool:
    """Teste l'acces demande sans attendre, creer ni tronquer la base."""
    mode = "rb" if lecture_seule else "r+b"
    try:
        with chemin.open(mode) as fichier:
            if os.name == "nt":
                return False

            import fcntl

            # Sous Unix, l'ouverture seule ne teste pas le verrou de DuckDB.
            verrou = fcntl.LOCK_SH if lecture_seule else fcntl.LOCK_EX
            try:
                fcntl.lockf(fichier, verrou | fcntl.LOCK_NB)
            except OSError as erreur:
                return erreur.errno in (errno.EACCES, errno.EAGAIN)
    except OSError as erreur:
        # Sous Windows, un conflit de partage et un refus de droits peuvent
        # tous deux donner EACCES a l'ouverture. La cause DuckDB reste visible.
        return os.name == "nt" and erreur.errno in (errno.EACCES, errno.EAGAIN)
    return False


@contextmanager
def connexion(lecture_seule: bool = False) -> Iterator[duckdb.DuckDBPyConnection]:
    """Ouvre une connexion et garantit sa fermeture, meme en cas d'erreur."""
    try:
        con = duckdb.connect(str(BASE_DUCKDB), read_only=lecture_seule)
    except duckdb.IOException as erreur:
        try:
            base_absente = lecture_seule and not BASE_DUCKDB.exists()
        except OSError:
            base_absente = False

        if base_absente:
            conseil_connexion = 'construisez la base en suivant la section "Lancer" du README.'
        elif _base_verrouillee(BASE_DUCKDB, lecture_seule):
            conseil_connexion = (
                "fermez les autres sessions DuckDB - console Python, "
                "extension VS Code, autre terminal - puis relancez."
            )
        else:
            conseil_connexion = "corrigez l'erreur signalee ci-dessus, puis relancez."

        raise RuntimeError(
            f"impossible d'ouvrir {BASE_DUCKDB}\n"
            f" cause : {erreur}\n"
            f" que faire : {conseil_connexion}"
        ) from erreur

    logger.debug("connexion ouverte (lecture_seule=%s)", lecture_seule)
    try:
        yield con
    finally:
        con.close()
        logger.debug("connexion fermee")
