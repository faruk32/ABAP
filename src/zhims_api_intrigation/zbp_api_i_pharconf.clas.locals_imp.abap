CLASS lhc_apiConfiguration DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR apiConfiguration RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR apiConfiguration RESULT result.

ENDCLASS.

CLASS lhc_apiConfiguration IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.

*CLASS lhc_apiConfiguration DEFINITION INHERITING FROM cl_abap_behavior_saver.
* PROTECTED SECTION.
*    METHODS finalize          REDEFINITION.
*    METHODS check_before_save REDEFINITION.
*    METHODS save_modified     REDEFINITION.
*ENDCLASS.
*
*CLASS lhc_apiConfiguration IMPLEMENTATION.
*
*  METHOD finalize.
*    " your API call goes here
*  ENDMETHOD.
*
*  METHOD check_before_save.
*  ENDMETHOD.
*
*  METHOD save_modified.
*  ENDMETHOD.
*
*ENDCLASS.
