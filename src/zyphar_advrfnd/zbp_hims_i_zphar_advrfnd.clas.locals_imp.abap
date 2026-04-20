CLASS LHC_ZHIMS_I_ZPHAR_ADVRFND DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_ZPHAR_ADVRFND RESULT RESULT.

    METHODS SYS_FIELDS FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_ZPHAR_ADVRFND~SYS_FIELDS.

*    METHODS EARLYNUMBERING_CREATE FOR NUMBERING
*      IMPORTING ENTITIES FOR CREATE ZHIMS_I_ZPHAR_ADVRFND.

ENDCLASS.

CLASS LHC_ZHIMS_I_ZPHAR_ADVRFND IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

*  METHOD earlynumbering_create.

*        SELECT SINGLE FROM zphar_advrfnd FIELDS MAX( zadv_rfnd_no )  INTO @DATA(id_max).
*    LOOP AT entities INTO DATA(entity).
*
*      id_max += 1.
*      entity-ZadvRfndNo = id_max.
*
*      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zphar_advrfnd.
*    ENDLOOP.

*  ENDMETHOD.

  METHOD sys_fields.

  DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zphar_advrfnd,
        failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zphar_advrfnd,
        reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zphar_advrfnd.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zhims_i_zphar_advrfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_advrfnd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(phar_advrfnd)
     FAILED DATA(phar_advrfnd_read_failed).


    MODIFY ENTITIES OF zhims_i_zphar_advrfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_advrfnd

   UPDATE
   FIELDS ( zdate ztime ) WITH
     VALUE #( FOR advrfnd IN phar_advrfnd (

                   %key = advrfnd-%key
                   %is_draft = advrfnd-%is_draft
                   ZadvRfndNo = advrfnd-ZadvRfndNo
                   ZpatientId = advrfnd-ZpatientId
                   zdate = sys_date
                   ztime = systime_local

                %control = VALUE #(

                   zdate    = if_abap_behv=>mk-on
                   ztime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED reported_resp.


  ENDMETHOD.

ENDCLASS.
