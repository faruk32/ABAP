CLASS lhc_zhims_i_diet_asgmt DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_diet_asgmt RESULT result.
    METHODS zbp_create FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_diet_asgmt~zbp_create.

ENDCLASS.

CLASS lhc_zhims_i_diet_asgmt IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD zbp_create.




  ENDMETHOD.



ENDCLASS.
