CLASS lhc_zi_scheme_rttyp DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_scheme_rttyp RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zi_scheme_rttyp.
**********************************************************************
ENDCLASS.

CLASS lhc_zi_scheme_rttyp IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
  SELECT SINGLE FROM zscheme_rttyp_ty FIELDS MAX( sid )  INTO @DATA(id_max).

    LOOP AT entities INTO DATA(entity).

      id_max += 1.
      entity-Sid = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zi_scheme_rttyp.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
