CLASS lhc_zipd_i_spr_api_log DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR spr_api
        RESULT result.
ENDCLASS.

CLASS lhc_zipd_i_spr_api_log IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
ENDCLASS.
