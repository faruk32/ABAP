CLASS lsc_zuser_i_location DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zuser_i_location IMPLEMENTATION.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Userlocation DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Userlocation RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Userlocation RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Userlocation RESULT result.
    METHODS username FOR DETERMINE ON MODIFY
      IMPORTING keys FOR userlocation~username.

ENDCLASS.

CLASS lhc_Userlocation IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD username.
    READ ENTITIES OF zuser_i_location
    IN LOCAL MODE ENTITY Userlocation
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_user).
    LOOP AT it_user INTO DATA(ls_user).

      SELECT SINGLE PersonFullName FROM I_BusinessUserBasic
        WHERE BusinessPartner = @ls_user-Userid
        INTO @DATA(lv_username).

      MODIFY ENTITIES OF zuser_i_location IN LOCAL MODE ENTITY Userlocation UPDATE FIELDS ( Name ) WITH VALUE  #( ( %key = ls_user-%key
      %is_draft = ls_user-%is_draft
      Name = lv_username
      %control  = VALUE #( Name = if_abap_behv=>mk-on ) ) ).

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
