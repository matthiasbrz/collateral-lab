"""Ouverture d'une connexion a l'entrepot DuckDB."""

import logging
from collections.abc import Iterator
from contextlib import contextmanager

import duckdb

from collateral.config import BASE_DUCKDB

logger = logging.getLogger(__name__)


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

        cause = str(erreur)
        if base_absente:
            conseil_connexion = 'construisez la base en suivant la section "Lancer" du README.'
        elif any(
            indice in cause
            for indice in (
                "File is already open in",
                "Conflicting lock is held",
                "being used by another process",
                "utilisé par un autre processus",
            )
        ):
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
