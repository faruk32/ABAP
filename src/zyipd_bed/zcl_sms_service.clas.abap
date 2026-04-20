"**********************************************************************
" Class written by: Pritam Chattopadhyay
" On: 22-02-2026
" Purpose: Use this global class to send SMS using MYVFIRST API
"**********************************************************************
CLASS ZCL_SMS_SERVICE DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES IF_BGMC_OP_SINGLE.

    CLASS-DATA:
        GT_SMS_QUEUE TYPE STANDARD TABLE OF ZSMS_QUEUE.

    CLASS-METHODS:
      SAVE_QUEUE.

    CONSTANTS:
      GC_EVENT_ADMISSION   TYPE STRING VALUE 'ADMISSION',
      GC_EVENT_BEDTRANSFER TYPE STRING VALUE 'BED_TRANSFER'.

    TYPES:
      BEGIN OF TY_SMS,
        PATIENT_ID TYPE ZPATIENT_ID,
        ADM_ID     TYPE ZADM_ID,
        ZMOB       TYPE ZPHONE_NO,
        MESSAGE    TYPE STRING,
      END OF TY_SMS.

    TYPES:
      BEGIN OF TY_RESULT,
        SUCCESS          TYPE ABAP_BOOL,
        HTTP_STATUS      TYPE INT4,
        GATEWAY_RESPONSE TYPE STRING,
        ERROR_TEXT       TYPE STRING,
      END OF TY_RESULT.

    METHODS:
      SEND_SMS_SYNC
        IMPORTING
          IS_SMS   TYPE TY_SMS
          IV_EVENT TYPE STRING.

    METHODS BUILD_MESSAGE
      IMPORTING
                IV_EVENT           TYPE STRING
                IV_PAT_NAME        TYPE STRING
                IV_PAT_BEDID       TYPE CHAR10
                IV_CHANGABLE_BEDID TYPE CHAR10
                IV_UNDER_DOC       TYPE CHAR40
      RETURNING VALUE(RV_TEXT)     TYPE STRING.

    METHODS BUILD_MESSAGE_ADM
      IMPORTING
                IV_EVENT           TYPE STRING
                IV_PAT_NAME        TYPE STRING
                IV_PAT_BEDID       TYPE CHAR30
                IV_CHANGABLE_BEDID TYPE CHAR30
                IV_UNDER_DOC       TYPE CHAR40
      RETURNING VALUE(RV_TEXT)     TYPE STRING.

    METHODS ENQUEUE_SMS
      IMPORTING
        IS_SMS   TYPE TY_SMS
        IV_EVENT TYPE STRING.

    METHODS PROCESS_QUEUE.

    METHODS SEND_SMS
      IMPORTING IS_SMS           TYPE TY_SMS
      RETURNING VALUE(RS_RESULT) TYPE TY_RESULT.

ENDCLASS.



CLASS ZCL_SMS_SERVICE IMPLEMENTATION.


  METHOD BUILD_MESSAGE.
    CASE IV_EVENT.
      WHEN GC_EVENT_ADMISSION.
        RV_TEXT = |New Admission Pt name- { IV_PAT_NAME } Bed no- { IV_PAT_BEDID } Under doctors name - { IV_UNDER_DOC } Desun Hospital Kolkata|.

      WHEN GC_EVENT_BEDTRANSFER.
        RV_TEXT = |Patient { IV_PAT_NAME } bed no { IV_PAT_BEDID } to shifted to bed no { IV_CHANGABLE_BEDID } - Desun Hospital Kolkata|.
    ENDCASE.
  ENDMETHOD.


  METHOD BUILD_MESSAGE_ADM.
    CASE IV_EVENT.
      WHEN GC_EVENT_ADMISSION.
        RV_TEXT = |New Admission Pt name- { IV_PAT_NAME } Bed no- { IV_PAT_BEDID } Under doctors name - { IV_UNDER_DOC } Desun Hospital Kolkata|.

      WHEN GC_EVENT_BEDTRANSFER.
        RV_TEXT = |Patient { IV_PAT_NAME } bed no { IV_PAT_BEDID } to shifted to bed no { IV_CHANGABLE_BEDID } - Desun Hospital Kolkata|.
    ENDCASE.
  ENDMETHOD.


  METHOD ENQUEUE_SMS.

    DATA LS_QUEUE TYPE ZSMS_QUEUE.

    " REMOVED: ls_queue-client = sy-mandt. (Let the system handle this)

    TRY.
        LS_QUEUE-UUID = CL_SYSTEM_UUID=>CREATE_UUID_X16_STATIC( ).
      CATCH CX_UUID_ERROR.
        RETURN. " Exit gracefully if UUID fails
    ENDTRY.

    LS_QUEUE-PATIENT_ID  = IS_SMS-PATIENT_ID.
    LS_QUEUE-ADM_ID      = IS_SMS-ADM_ID.
    LS_QUEUE-EVENT_CODE  = IV_EVENT.
    LS_QUEUE-ZMOB        = IS_SMS-ZMOB.
    LS_QUEUE-MESSAGE     = IS_SMS-MESSAGE.
    LS_QUEUE-STATUS      = 'NEW'.
    LS_QUEUE-RETRY_COUNT = 0.
    GET TIME STAMP FIELD LS_QUEUE-CREATED_AT.

    " FIX: Do NOT insert to DB here. Append to the global static table instead.
    APPEND LS_QUEUE TO GT_SMS_QUEUE.

  ENDMETHOD.


  METHOD SEND_SMS_SYNC.
    DATA LS_QUEUE TYPE ZSMS_QUEUE.

    " 1. Prepare the Queue Record
    TRY.
        LS_QUEUE-UUID = CL_SYSTEM_UUID=>CREATE_UUID_X16_STATIC( ).
      CATCH CX_UUID_ERROR.
        RETURN.
    ENDTRY.

    LS_QUEUE-PATIENT_ID  = IS_SMS-PATIENT_ID.
    LS_QUEUE-ADM_ID      = IS_SMS-ADM_ID.
    LS_QUEUE-EVENT_CODE  = IV_EVENT.
    LS_QUEUE-ZMOB        = IS_SMS-ZMOB.
    LS_QUEUE-MESSAGE     = IS_SMS-MESSAGE.
    GET TIME STAMP FIELD LS_QUEUE-CREATED_AT.

    " 2. INSTANTLY FIRE THE HTTP API CALL
    " (This will not dump here because it will be triggered from ON MODIFY)
    DATA(LS_RESULT) = ME->SEND_SMS( IS_SMS ).

    " 3. Update the record with the actual API result
    IF LS_RESULT-SUCCESS = ABAP_TRUE.
      LS_QUEUE-STATUS = 'SENT'.
    ELSE.
      LS_QUEUE-STATUS = 'FAILED'.
    ENDIF.

    LS_QUEUE-HTTP_STATUS      = LS_RESULT-HTTP_STATUS.
    LS_QUEUE-GATEWAY_RESPONSE = LS_RESULT-GATEWAY_RESPONSE.
    LS_QUEUE-ERROR_TEXT       = LS_RESULT-ERROR_TEXT.
    LS_QUEUE-RETRY_COUNT      = 0.
    GET TIME STAMP FIELD LS_QUEUE-SENT_AT.

    " 4. Append to static memory (Do NOT use INSERT here)
    APPEND LS_QUEUE TO GT_SMS_QUEUE.
  ENDMETHOD.


  METHOD SAVE_QUEUE.

    IF GT_SMS_QUEUE IS NOT INITIAL.
      INSERT ZSMS_QUEUE FROM TABLE @GT_SMS_QUEUE.
      CLEAR GT_SMS_QUEUE. " Clear it after saving to prevent duplicate inserts
    ENDIF.

  ENDMETHOD.


  METHOD PROCESS_QUEUE.

    " 1. Find the newly queued messages from this exact transaction
    SELECT * FROM ZSMS_QUEUE
      WHERE STATUS = 'NEW' OR ( STATUS = 'FAILED' AND RETRY_COUNT < 3 )
      INTO TABLE @DATA(LT_QUEUE)
      UP TO 100 ROWS.

    IF LT_QUEUE IS INITIAL.
      RETURN.
    ENDIF.

    " 2. Loop through and send the HTTP requests
    LOOP AT LT_QUEUE ASSIGNING FIELD-SYMBOL(<FS_QUEUE>).
      DATA(LS_SMS) = VALUE TY_SMS(
        PATIENT_ID = <FS_QUEUE>-PATIENT_ID
        ADM_ID     = <FS_QUEUE>-ADM_ID
        ZMOB       = <FS_QUEUE>-ZMOB
        MESSAGE    = <FS_QUEUE>-MESSAGE
      ).

      " Trigger the MYVFIRST API
      DATA(LS_RESULT) = SEND_SMS( LS_SMS ).

      " Update the status based on HTTP result
      IF LS_RESULT-SUCCESS = ABAP_TRUE.
        <FS_QUEUE>-STATUS = 'SENT'.
      ELSE.
        <FS_QUEUE>-STATUS = 'FAILED'.
        <FS_QUEUE>-RETRY_COUNT += 1.
      ENDIF.

      <FS_QUEUE>-HTTP_STATUS      = LS_RESULT-HTTP_STATUS.
      <FS_QUEUE>-GATEWAY_RESPONSE = LS_RESULT-GATEWAY_RESPONSE.
      <FS_QUEUE>-ERROR_TEXT       = LS_RESULT-ERROR_TEXT.
      GET TIME STAMP FIELD <FS_QUEUE>-SENT_AT.
    ENDLOOP.

    " 3. Update the database table with the SENT/FAILED status
    " RAP will handle the final COMMIT WORK for us.
    UPDATE ZSMS_QUEUE FROM TABLE @LT_QUEUE.


*    SELECT * FROM ZSMS_QUEUE
*      WHERE STATUS = 'NEW' OR ( STATUS = 'FAILED' AND RETRY_COUNT < 3 )
*      INTO TABLE @DATA(LT_QUEUE)
*      UP TO 100 ROWS.
*
*    IF LT_QUEUE IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    LOOP AT LT_QUEUE ASSIGNING FIELD-SYMBOL(<FS_QUEUE>).
*      DATA(LS_SMS) = VALUE TY_SMS(
*        PATIENT_ID = <FS_QUEUE>-PATIENT_ID
*        ADM_ID     = <FS_QUEUE>-ADM_ID
*        ZMOB       = <FS_QUEUE>-ZMOB
*        MESSAGE    = <FS_QUEUE>-MESSAGE
*      ).
*
*      DATA(LS_RESULT) = SEND_SMS( LS_SMS ).
*
*      IF LS_RESULT-SUCCESS = ABAP_TRUE.
*        <FS_QUEUE>-STATUS = 'SENT'.
*      ELSE.
*        <FS_QUEUE>-STATUS = 'FAILED'.
*        <FS_QUEUE>-RETRY_COUNT += 1.
*      ENDIF.
*
*      <FS_QUEUE>-HTTP_STATUS      = LS_RESULT-HTTP_STATUS.
*      <FS_QUEUE>-GATEWAY_RESPONSE = LS_RESULT-GATEWAY_RESPONSE.
*      <FS_QUEUE>-ERROR_TEXT       = LS_RESULT-ERROR_TEXT.
*      GET TIME STAMP FIELD <FS_QUEUE>-SENT_AT.
*    ENDLOOP.
*
*    " Bulk update the queue table
*    UPDATE ZSMS_QUEUE FROM TABLE @LT_QUEUE.
  ENDMETHOD.


  METHOD SEND_SMS.
    DATA: LO_DESTINATION TYPE REF TO IF_HTTP_DESTINATION,
          LO_CLIENT      TYPE REF TO IF_WEB_HTTP_CLIENT,
          LO_REQUEST     TYPE REF TO IF_WEB_HTTP_REQUEST,
          LO_RESPONSE    TYPE REF TO IF_WEB_HTTP_RESPONSE,
          LV_ENCODED     TYPE STRING,
          LV_QUERY       TYPE STRING.

    CLEAR RS_RESULT.

    TRY.
        " 1. URL Encode the message to handle spaces and special characters safely
        LV_ENCODED = CL_WEB_HTTP_UTILITY=>ESCAPE_URL( IS_SMS-MESSAGE ).

        " 2. Get destination from the Communication Arrangement
        LO_DESTINATION = CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_COMM_ARRANGEMENT( COMM_SCENARIO = 'YY1_SMS_OUTBOUND_MYVFIRST' ).

        " 3. Create HTTP client
        LO_CLIENT = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_DESTINATION ).
        LO_REQUEST = LO_CLIENT->GET_HTTP_REQUEST( ).

        " 4. Build the query string containing the API parameters and credentials
*        LV_QUERY = |/smpp/sendsms| &&
*                   |?username=desunapi| &&
*                   |&password=desunapi123| &&
*                   |&to={ IS_SMS-ZMOB }| &&
*                   |&from=DESUNH| &&
*                   |&udh=| &&
*                   |&text={ LV_ENCODED }| &&
*                   |&dlr-mask=19&dlr-url|.

        LV_QUERY = |?username=desunapi| &&
        |&password=desunapi123| &&
        |&to={ IS_SMS-ZMOB }| &&
        |&from=DESUNH| &&
        |&udh=| &&
        |&text={ LV_ENCODED }| &&
        |&dlr-mask=19&dlr-url|.

        " 5. Set the URI and Method
        LO_REQUEST->SET_URI_PATH( LV_QUERY ).
        LO_REQUEST->SET_HEADER_FIELD( I_NAME = '~request_method' I_VALUE = 'GET' ).

        " 6. Execute the HTTP GET request
        LO_RESPONSE = LO_CLIENT->EXECUTE( I_METHOD = IF_WEB_HTTP_CLIENT=>GET ).

        " 7. Handle Response
        DATA(LS_STATUS) = LO_RESPONSE->GET_STATUS( ).
        RS_RESULT-HTTP_STATUS      = CONV INT4( LS_STATUS-CODE ).
        RS_RESULT-GATEWAY_RESPONSE = LO_RESPONSE->GET_TEXT( ).
        RS_RESULT-SUCCESS          = XSDBOOL( RS_RESULT-HTTP_STATUS = 200 ).

      CATCH CX_ROOT INTO DATA(LX_ERROR).
        RS_RESULT-SUCCESS    = ABAP_FALSE.
        RS_RESULT-ERROR_TEXT = LX_ERROR->GET_TEXT( ).
    ENDTRY.
  ENDMETHOD.


  METHOD IF_BGMC_OP_SINGLE~EXECUTE.
    ME->PROCESS_QUEUE( ).
  ENDMETHOD.
ENDCLASS.
