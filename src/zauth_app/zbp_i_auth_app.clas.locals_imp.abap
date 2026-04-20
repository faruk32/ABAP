CLASS lhc_ZI_AUTH_APP DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_auth_app RESULT result.
    METHODS det_username FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_auth_app~det_username.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_auth_app RESULT result.

ENDCLASS.

CLASS lhc_ZI_AUTH_APP IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD det_username.
    READ ENTITIES OF zi_auth_app IN LOCAL MODE
     ENTITY zi_auth_app  ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(admin_auths)
        FAILED DATA(admin_auth_failed).
    DATA  lv_user_name TYPE c LENGTH 40.
    LOOP AT admin_auths INTO DATA(ls_auth).
      SELECT SINGLE PersonFullName FROM I_BusinessUserBasic
      WHERE BusinessPartner = @ls_auth-Userid
      INTO @lv_user_name.
      SELECT SINGLE text FROM zvh_appname
      WHERE value_low = @ls_auth-Appname
      INTO @DATA(lv_app).
    ENDLOOP.
    MODIFY ENTITIES OF zi_auth_app IN LOCAL MODE
    ENTITY zi_auth_app
    UPDATE
    FIELDS ( Username Apptext ) WITH
     VALUE #( FOR adm_auth IN admin_auths (

               %key = adm_auth-%key
               %is_draft = adm_auth-%is_draft
               Username = lv_user_name
               Apptext = lv_app
               ) )
     MAPPED DATA(mapped_resp)
     FAILED DATA(failed_resp)
     REPORTED  DATA(reported_resp).

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.
