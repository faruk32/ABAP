CLASS lhc_zi_zbill_head_ty DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_zbill_head_ty RESULT result.
       METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zi_zbill_head_ty.
**********************************************************************
ENDCLASS.

CLASS lhc_zi_zbill_head_ty IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
 SELECT SINGLE FROM zbill_head_ty FIELDS MAX( billheadid )  INTO @DATA(id_max).

    LOOP AT entities INTO DATA(entity).

      id_max += 1.
      entity-Billheadid = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zi_zbill_head_ty.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
