CLASS lhc_zi_zpattern_ty DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_zpattern_ty RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zi_zpattern_ty.
**********************************************************************
ENDCLASS.

CLASS lhc_zi_zpattern_ty IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
  SELECT SINGLE FROM zpattern_ty FIELDS MAX( pid )  INTO @DATA(id_max).

    LOOP AT entities INTO DATA(entity).

      id_max += 1.
      entity-Pid = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zi_zpattern_ty.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
