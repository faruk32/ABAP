CLASS lhc_ZI_FOOD_HABIT DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_food_habit RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_FOOD_HABIT IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
