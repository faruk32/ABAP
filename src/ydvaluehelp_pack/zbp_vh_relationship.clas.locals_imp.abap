CLASS lhc_ZVH_RELATIONSHIP DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zvh_relationship RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZVH_RELATIONSHIP IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
