CLASS LSC_ZMIS_I_OPD_PDF_HDR DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

*    METHODS SAVE_MODIFIED REDEFINITION.

ENDCLASS.

CLASS LSC_ZMIS_I_OPD_PDF_HDR IMPLEMENTATION.

*  METHOD SAVE_MODIFIED.
*
*    " Check if there are any created entities
*    IF CREATE-ZMIS_I_OPD_PDF_HDR IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    " Prepare data for updates and creations
*    DATA: LT_HEADER_UPDATE TYPE TABLE FOR UPDATE ZMIS_I_OPD_PDF_HDR,
*          LT_RCPT_CREATE   TYPE TABLE FOR CREATE ZMIS_I_OPD_PDF_HDR\_RCPT_ITEM,
*          LT_RFND_CREATE   TYPE TABLE FOR CREATE ZMIS_I_OPD_PDF_HDR\_RFND_ITEM.
*
*    " Process each created header entry
*    LOOP AT CREATE-ZMIS_I_OPD_PDF_HDR INTO DATA(OPD_PDF_HDR_CRT).
*
*      " Skip if date range is not provided
*      IF OPD_PDF_HDR_CRT-MISFRMDATE IS INITIAL OR OPD_PDF_HDR_CRT-MISTODATE IS INITIAL.
*        CONTINUE.
*      ENDIF.
*
*      " Generate unique OPD Bill number
*      DATA(LV_OPD_BILL) = |OPD{ SY-DATUM }{ SY-UZEIT }{ SY-TABIX }|.
*
*      " Fetch Receipt Items based on date range
*      SELECT * FROM ZOPD_RCPT_BILL
*        WHERE OPDDATE >= @OPD_PDF_HDR_CRT-MISFRMDATE
*          AND OPDDATE <= @OPD_PDF_HDR_CRT-MISTODATE
*          INTO TABLE @DATA(LT_RECEIPT_ITEMS).
*
*      " Fetch Refund Items based on date range
*      SELECT * FROM ZOPD_BILL
*        WHERE REFUND_AMOUNT > 0
*          AND REFUNDDATE >= @OPD_PDF_HDR_CRT-MISFRMDATE
*          AND REFUNDDATE <= @OPD_PDF_HDR_CRT-MISTODATE
*          INTO TABLE @DATA(LT_REFUND_ITEMS).
*
*      " Calculate total amount from receipt items
*      DATA(LV_TOTAL_AMOUNT) = REDUCE DECFLOAT34( INIT SUM = 0
*                                                FOR ITEM IN LT_RECEIPT_ITEMS
*                                                NEXT SUM = SUM + ITEM-OPDAMOUNT ).
*
*      " Add to header update table with proper %control structure
*      APPEND VALUE #( %TKY = OPD_PDF_HDR_CRT-%KEY
*                     OPDBILL = LV_OPD_BILL
*                     RCPTNO = |RCPT{ LV_OPD_BILL }|
*                     RCPTDATE = SY-DATUM
*                     MISFRMDATE = OPD_PDF_HDR_CRT-MISFRMDATE
*                     MISTODATE = OPD_PDF_HDR_CRT-MISTODATE
*                     MISFRMTIME = OPD_PDF_HDR_CRT-MISFRMTIME
*                     MISTOTIME = OPD_PDF_HDR_CRT-MISTOTIME
*                     TOTAMT = LV_TOTAL_AMOUNT
*                     CUKY = 'INR'
*                     ZUSER = SY-UNAME
*                     CRTMSTMP = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                     ZCREATEDBY = SY-UNAME
*                     ZCREATEDAT = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                     ZCHNGDBY = SY-UNAME
*                     ZLCLLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                     ZLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                     %CONTROL = VALUE #( OPDBILL = IF_ABAP_BEHV=>MK-ON
*                                        RCPTNO = IF_ABAP_BEHV=>MK-ON
*                                        RCPTDATE = IF_ABAP_BEHV=>MK-ON
*                                        MISFRMDATE = IF_ABAP_BEHV=>MK-ON
*                                        MISTODATE = IF_ABAP_BEHV=>MK-ON
*                                        MISFRMTIME = IF_ABAP_BEHV=>MK-ON
*                                        MISTOTIME = IF_ABAP_BEHV=>MK-ON
*                                        TOTAMT = IF_ABAP_BEHV=>MK-ON
*                                        CUKY = IF_ABAP_BEHV=>MK-ON
*                                        ZUSER = IF_ABAP_BEHV=>MK-ON
*                                        CRTMSTMP = IF_ABAP_BEHV=>MK-ON
*                                        ZCREATEDBY = IF_ABAP_BEHV=>MK-ON
*                                        ZCREATEDAT = IF_ABAP_BEHV=>MK-ON
*                                        ZCHNGDBY = IF_ABAP_BEHV=>MK-ON
*                                        ZLCLLASTCHANGED = IF_ABAP_BEHV=>MK-ON
*                                        ZLASTCHANGED = IF_ABAP_BEHV=>MK-ON ) ) TO LT_HEADER_UPDATE.
*
*      " Prepare receipt item data for creation
*      DATA(LV_RCPT_COUNTER) = 0.
*      SORT LT_RECEIPT_ITEMS BY OPD_BILL SLNO OPDDATE DESCENDING.
*      LOOP AT LT_RECEIPT_ITEMS INTO DATA(LS_RECEIPT_ITEM).
*        LV_RCPT_COUNTER = LV_RCPT_COUNTER + 1.
*        IF LS_RECEIPT_ITEM-SLNO IS INITIAL OR LS_RECEIPT_ITEM-SLNO = 0.
*          LS_RECEIPT_ITEM-SLNO = LV_RCPT_COUNTER.
*        ENDIF.
*        APPEND VALUE #( %TKY = OPD_PDF_HDR_CRT-%KEY
*                       %TARGET = VALUE #( ( %CID = |RCPT{ LV_RCPT_COUNTER }|
*                                           OPD_BILL = LV_OPD_BILL
*                                           SLNO = LS_RECEIPT_ITEM-SLNO
*                                           PAYER = LS_RECEIPT_ITEM-PAYER
*                                           PAYERUHID = LS_RECEIPT_ITEM-PAYERUHID
*                                           PAYMENTMODE = LS_RECEIPT_ITEM-PAYMENTMODE
*                                           OPDAMOUNT = LS_RECEIPT_ITEM-OPDAMOUNT
*                                           MARCHANTBANK = LS_RECEIPT_ITEM-MARCHANTBANK
*                                           TRACENO = LS_RECEIPT_ITEM-TRACENO
*                                           APPROVALCODE = LS_RECEIPT_ITEM-APPROVALCODE
*                                           ECSNO = LS_RECEIPT_ITEM-ECSNO
*                                           CHEQUENO = LS_RECEIPT_ITEM-CHEQUENO
*                                           DOCUMENTSNO = LS_RECEIPT_ITEM-DOCUMENTSNO
*                                           OPDDATE = LS_RECEIPT_ITEM-OPDDATE
*                                           BANK = LS_RECEIPT_ITEM-BANK
*                                           CUKY = LS_RECEIPT_ITEM-CUKY
*                                           ZCREATEDBY = SY-UNAME
*                                           ZCREATEDAT = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                                           ZCHNGDBY = SY-UNAME
*                                           ZLLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*                                           ZLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ) ) ) )
*               TO LT_RCPT_CREATE.
*      ENDLOOP.
*
*      " Prepare refund item data for creation
*      DATA(LV_RFND_COUNTER) = 0.
*      LOOP AT LT_REFUND_ITEMS INTO DATA(LS_REFUND_ITEM).
*        LV_RFND_COUNTER = LV_RFND_COUNTER + 1.
*
*        " Handle initial/empty values with proper defaults
*        DATA(LV_RFND_OPD_BILL) = COND #( WHEN LS_REFUND_ITEM-OPD_BILL IS NOT INITIAL
*                                         THEN LS_REFUND_ITEM-OPD_BILL
*                                         ELSE 'DUMMY' ).
*        DATA(LV_RFND_PAYER) = COND #( WHEN LS_REFUND_ITEM-PAYER IS NOT INITIAL
*                                      THEN LS_REFUND_ITEM-PAYER
*                                      ELSE 'DUMMY' ).
*        DATA(LV_RFND_PAYERUHID) = COND #( WHEN LS_REFUND_ITEM-PAYERUHID IS NOT INITIAL
*                                          THEN LS_REFUND_ITEM-PAYERUHID
*                                          ELSE 'DUMMY' ).
*
*        APPEND VALUE #( %TKY = OPD_PDF_HDR_CRT-%KEY
*                       %TARGET = VALUE #( ( %CID = |RFND{ LV_RFND_COUNTER }|
*                                           OPDBILL = LV_OPD_BILL
*                                           RFNDNO = |R{ LV_RFND_OPD_BILL }|
*                                           PAYER = LV_RFND_PAYER
*                                           PAYERUHID = LV_RFND_PAYERUHID
*                                           PAYERNAME = LS_REFUND_ITEM-PAYERNAME
*                                           PATIENT_ID = LS_REFUND_ITEM-PATIENT_ID
*                                           PAT_NAME = LS_REFUND_ITEM-PAT_NAME
*                                           ZDATE = LS_REFUND_ITEM-ZDATE
*                                           ZTIME = LS_REFUND_ITEM-ZTIME
*                                           EITHER = LS_REFUND_ITEM-EITHER
*                                           PAYMENTMODE = 'CASH'
*                                           CUKY = LS_REFUND_ITEM-CUKY_FIELD
*                                           GROSS_AMOUNT = LS_REFUND_ITEM-GROSS_AMOUNT
*                                           DISCOUNT = LS_REFUND_ITEM-DISCOUNT
*                                           AMOUNT = LS_REFUND_ITEM-AMOUNT
*                                           NET_AMOUNT = LS_REFUND_ITEM-NET_AMOUNT
*                                           REFUND_AMOUNT = LS_REFUND_ITEM-REFUND_AMOUNT
*                                           REFUNDDATE = LS_REFUND_ITEM-REFUNDDATE
*                                           REFUNDEDBY = LS_REFUND_ITEM-REFUNDEDBY
*                                           DUE_AMOUNT = LS_REFUND_ITEM-DUE_AMOUNT
*                                           RCPT_AMOUNT = LS_REFUND_ITEM-RCPT_AMOUNT
**                                           ZCREATEDBY = SY-UNAME
**                                           ZCREATEDAT = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
**                                           ZCHNGDBY = SY-UNAME
**                                           ZLLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
**                                           ZLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
*) ) )
*               TO LT_RFND_CREATE.
*      ENDLOOP.
*
*    ENDLOOP.
*
*    " Execute all modifications in sequence
*    IF LT_HEADER_UPDATE IS NOT INITIAL.
*      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*        ENTITY ZMIS_I_OPD_PDF_HDR
*        UPDATE FIELDS ( OPDBILL RCPTNO RCPTDATE MISFRMDATE MISTODATE MISFRMTIME MISTOTIME TOTAMT
*                       CUKY ZUSER CRTMSTMP ZCREATEDBY ZCREATEDAT ZCHNGDBY
*                       ZLCLLASTCHANGED ZLASTCHANGED )
*        WITH LT_HEADER_UPDATE.
*    ENDIF.
*
*    " Create receipt items
*    IF LT_RCPT_CREATE IS NOT INITIAL.
*      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*        ENTITY ZMIS_I_OPD_PDF_HDR
*        CREATE BY \_RCPT_ITEM
*        FROM LT_RCPT_CREATE.
*    ENDIF.
*
*    " Create refund items
*    IF LT_RFND_CREATE IS NOT INITIAL.
*      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*        ENTITY ZMIS_I_OPD_PDF_HDR
*        CREATE BY \_RFND_ITEM
*        FROM LT_RFND_CREATE.
*    ENDIF.
*
*  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZMIS_I_OPD_PDF_HDR DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZMIS_I_OPD_PDF_HDR RESULT RESULT.

    METHODS PRINT_PDF FOR MODIFY
      IMPORTING KEYS FOR ACTION ZMIS_I_OPD_PDF_HDR~PRINT_PDF.
    METHODS POPULATE_DATA FOR MODIFY
      IMPORTING KEYS FOR ACTION ZMIS_I_OPD_PDF_HDR~POPULATE_DATA RESULT RESULT.
*    METHODS VALIDATE_DATE_RANGE FOR VALIDATE ON SAVE
*      IMPORTING KEYS FOR ZMIS_I_OPD_PDF_HDR~VALIDATE_DATE_RANGE.
    METHODS POPULATE_HEADER_AND_ITEMS FOR DETERMINE ON SAVE
      IMPORTING KEYS FOR ZMIS_I_OPD_PDF_HDR~POPULATE_HEADER_AND_ITEMS.

    METHODS:

      __JSON2ABAP
        IMPORTING
          IR_INPUT_DATA TYPE DATA
        CHANGING
          CR_ABAP_DATA  TYPE DATA.

ENDCLASS.

CLASS LHC_ZMIS_I_OPD_PDF_HDR IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD PRINT_PDF.

    " Data structure for OPD Receipt table
    TYPES: BEGIN OF TY_OPD_RCPT_ITEM,
             RCPT_ID  TYPE STRING,
             RCPT_DT  TYPE STRING,
             BILL_NO  TYPE STRING,
             PAT_NAME TYPE STRING,
             BILL_DT  TYPE STRING,
             TYPE     TYPE STRING,
             MODE     TYPE STRING,
             DOC_NO   TYPE STRING,
             RCPT_AMT TYPE STRING,
             HOSP_AMT TYPE STRING,
             LOGIN_ID TYPE STRING,
           END OF TY_OPD_RCPT_ITEM.

    " Data structure for Payment Category table
    TYPES: BEGIN OF TY_OPD_PAY_CAT_ITEM,
             PAY_MODE     TYPE STRING,
             PAY_MODE_AMT TYPE STRING,
           END OF TY_OPD_PAY_CAT_ITEM.

    " Data structure for Refund table
    TYPES: BEGIN OF TY_OPD_RFND_ITEM,
             RFND_NO  TYPE STRING,
             RFND_DT  TYPE STRING,
             BILL_NO  TYPE STRING,
             PAT_NAME TYPE STRING,
             BILL_DT  TYPE STRING,
             TYPE     TYPE STRING,
             MODE     TYPE STRING,
             RFND_AMT TYPE STRING,
             HOSP_AMT TYPE STRING,
             DR_AMT   TYPE STRING,
             LOGIN_ID TYPE STRING,
           END OF TY_OPD_RFND_ITEM.

    " Main XML structure
    TYPES: BEGIN OF TY_XML,
             FRM_DT            TYPE STRING,
             FRM_TIME          TYPE STRING,
             TO_DT             TYPE STRING,
             TO_TIME           TYPE STRING,
             RCVD_BY           TYPE STRING,
             TABLE_OPD_RCPT    TYPE STANDARD TABLE OF TY_OPD_RCPT_ITEM WITH NON-UNIQUE DEFAULT KEY,
             TOT_RCPT          TYPE STRING,
             TOT_HOSP          TYPE STRING,
             TABLE_OPD_PAY_CAT TYPE STANDARD TABLE OF TY_OPD_PAY_CAT_ITEM WITH NON-UNIQUE DEFAULT KEY,
             TOT_PAY_MODE_AMT  TYPE STRING,
             TABLE_OPD_RFND    TYPE STANDARD TABLE OF TY_OPD_RFND_ITEM WITH NON-UNIQUE DEFAULT KEY,
             TOT_RFND_AMT      TYPE STRING,
             TOT_HOSP_AMT      TYPE STRING,
             TOT_DR_AMT        TYPE STRING,
           END OF TY_XML.

    DATA: LS_XML      TYPE TY_XML,
          LT_XML      TYPE STANDARD TABLE OF TY_XML,
          LS_OPD_RCPT TYPE TY_OPD_RCPT_ITEM,
          LT_OPD_RCPT TYPE STANDARD TABLE OF TY_OPD_RCPT_ITEM,
          LS_PAY_CAT  TYPE TY_OPD_PAY_CAT_ITEM,
          LT_PAY_CAT  TYPE STANDARD TABLE OF TY_OPD_PAY_CAT_ITEM,
          LS_RFND     TYPE TY_OPD_RFND_ITEM,
          LT_RFND     TYPE STANDARD TABLE OF TY_OPD_RFND_ITEM
          .

    " Variables for calculations
    DATA: LV_TOT_RCPT         TYPE P DECIMALS 2,
          LV_TOT_HOSP         TYPE P DECIMALS 2,
          LV_TOT_PAY_MODE_AMT TYPE P DECIMALS 2,
          LV_TOT_RFND_AMT     TYPE P DECIMALS 2,
          LV_TOT_HOSP_AMT     TYPE P DECIMALS 2,
          LV_TOT_DR_AMT       TYPE P DECIMALS 2.

    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
          WA_XML TYPE TY_XML.

    TYPES :
      BEGIN OF TY_SCHEMA_BODY,
        XSD_SCHEMA  TYPE XSTRING,
        SCHEMA_NAME TYPE C LENGTH 30,
        NOTE        TYPE C LENGTH 280,
      END OF TY_SCHEMA_BODY,
      BEGIN OF TY_SCHEMA_BODY_IN,
        XSD_SCHEMA  TYPE STRING,
        SCHEMA_NAME TYPE C LENGTH 30,
        NOTE        TYPE C LENGTH 280,
      END OF TY_SCHEMA_BODY_IN,
      BEGIN OF TY_TEMPLATE_BODY,
        XDP_TEMPLATE        TYPE XSTRING,
        TEMPLATE_NAME       TYPE C LENGTH 30,
        DESCRIPTION         TYPE C LENGTH 280,
        NOTE                TYPE C LENGTH 280,
        LOCALE              TYPE C LENGTH 6,
        LANGUAGE            TYPE C LENGTH 280,
        MASTER_LANGUAGE     TYPE C LENGTH 280,
        BUSINESS_AREA       TYPE C LENGTH 280,
        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
      END OF TY_TEMPLATE_BODY,
      BEGIN OF TY_TEMPLATE_BODY_IN,
        XDP_TEMPLATE        TYPE STRING,
        TEMPLATE_NAME       TYPE C LENGTH 30,
        DESCRIPTION         TYPE C LENGTH 280,
        NOTE                TYPE C LENGTH 280,
        LOCALE              TYPE C LENGTH 6,
        LANGUAGE            TYPE C LENGTH 280,
        MASTER_LANGUAGE     TYPE C LENGTH 280,
        BUSINESS_AREA       TYPE C LENGTH 280,
        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
      END OF TY_TEMPLATE_BODY_IN,
      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
      BEGIN OF TY_FORM_BODY,
        FORM_NAME   TYPE C LENGTH 30,
        DESCRIPTION TYPE C LENGTH 280,
        NOTE        TYPE C LENGTH 30,
      END OF TY_FORM_BODY,
      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
      BEGIN OF TY_VERSION_HISTORY,
        VERSION_OBJECT_ID      TYPE STRING,
        VERSION_NUMBER         TYPE STRING,
        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
        LAST_MODIFICATION_DATE TYPE STRING,
      END OF TY_VERSION_HISTORY,
      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.

    DATA: RS_FORM TYPE TY_FORM_BODY.
    DATA: RS_FORM_RCPT TYPE TY_FORM_BODY.
    DATA: RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
    DATA: RS_TEMPLATE_RCPT TYPE TY_TEMPLATE_BODY.

    DATA: LV_CASH   TYPE STRING,
          LV_CREDIT TYPE STRING.

    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).

    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
      ENTITY ZMIS_I_OPD_PDF_HDR  ALL FIELDS WITH
       CORRESPONDING #( KEYS )
      RESULT DATA(LT_OPD_PDF)           "MIS OPD PDF
       FAILED DATA(LT_SPR_PDF_FAILED).

*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
* ENTITY ZMIS_I_OPD_PDF_HDR BY \_RCPT_ITEM
* ALL FIELDS WITH CORRESPONDING #( LT_OPD_PDF )
* RESULT DATA(LT_RCPT_ITEM_PDF)
* FAILED DATA(LT_RCPT_ITEM_PDF_FAILED).
*
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*    ENTITY ZMIS_I_OPD_PDF_HDR BY \_RFND_ITEM
*    ALL FIELDS WITH CORRESPONDING #( LT_OPD_PDF )
*    RESULT DATA(LT_RFND_ITEM_PDF)
*    FAILED DATA(LT_RFND_ITEM_PDF_FAILED).

    IF LT_OPD_PDF IS NOT INITIAL.
      READ TABLE LT_OPD_PDF INTO DATA(LS_OPD_PDF) INDEX 1.
      IF SY-SUBRC EQ 0 AND LS_OPD_PDF IS NOT INITIAL.
        WA_XML-FRM_DT = LS_OPD_PDF-MISFRMDATE.
        WA_XML-TO_DT = LS_OPD_PDF-MISTODATE.
        SELECT * FROM ZOPD_BILL
        WHERE RCPT_AMOUNT > 0
*        AND REFUND_AMOUNT < 0
        AND ZDATE BETWEEN @LS_OPD_PDF-MISFRMDATE AND @LS_OPD_PDF-MISTODATE
        INTO TABLE @DATA(LT_OPD_BILL_RCPT).

        SELECT * FROM ZOPD_BILL
        WHERE REFUND_AMOUNT > 0
*        AND RCPT_AMOUNT <= 0
        AND ZDATE BETWEEN @LS_OPD_PDF-MISFRMDATE AND @LS_OPD_PDF-MISTODATE
        INTO TABLE @DATA(LT_OPD_RFND).
      ENDIF.

    ENDIF.

    CLEAR: LS_OPD_RCPT, LS_XML.
    LOOP AT LT_OPD_BILL_RCPT ASSIGNING FIELD-SYMBOL(<FS_OPD_RCPT>).

      LS_OPD_RCPT-RCPT_ID  = <FS_OPD_RCPT>-OPD_BILL.
      LS_OPD_RCPT-RCPT_DT  = <FS_OPD_RCPT>-ZDATE.
      LS_OPD_RCPT-BILL_NO  = <FS_OPD_RCPT>-OPD_BILL_NO.
      LS_OPD_RCPT-PAT_NAME = <FS_OPD_RCPT>-PAT_NAME.
      LS_OPD_RCPT-BILL_DT  = <FS_OPD_RCPT>-ZDATE.
      LS_OPD_RCPT-TYPE     = <FS_OPD_RCPT>-EITHER.
      LS_OPD_RCPT-MODE     = <FS_OPD_RCPT>-BILL_SETTLE.
      LS_OPD_RCPT-DOC_NO   = <FS_OPD_RCPT>-REF.
      LS_OPD_RCPT-RCPT_AMT = <FS_OPD_RCPT>-RCPT_AMOUNT.
      LS_OPD_RCPT-HOSP_AMT = <FS_OPD_RCPT>-RCPT_AMOUNT.
      LS_OPD_RCPT-LOGIN_ID = SY-UNAME.

      LS_XML-TOT_RCPT = LS_XML-TOT_RCPT + <FS_OPD_RCPT>-RCPT_AMOUNT.
      IF <FS_OPD_RCPT>-BILL_SETTLE = 'CASH'.
        LV_CASH = LV_CASH + <FS_OPD_RCPT>-BILL_SETTLE.

      ELSEIF <FS_OPD_RCPT>-BILL_SETTLE = 'CREDIT'.
        LV_CREDIT = LV_CREDIT + <FS_OPD_RCPT>-BILL_SETTLE.
      ENDIF.

      APPEND LS_OPD_RCPT TO LT_OPD_RCPT.
      MOVE-CORRESPONDING LT_OPD_RCPT TO LS_XML-TABLE_OPD_RCPT.

    ENDLOOP.

    LS_PAY_CAT-PAY_MODE = 'CASH'.
    LS_PAY_CAT-PAY_MODE_AMT = LV_CASH.
    APPEND LS_PAY_CAT TO LT_PAY_CAT.

    LS_PAY_CAT-PAY_MODE = 'CREDIT'.
    LS_PAY_CAT-PAY_MODE_AMT = LV_CREDIT.
    APPEND LS_PAY_CAT TO LT_PAY_CAT.

    MOVE-CORRESPONDING LT_PAY_CAT TO WA_XML-TABLE_OPD_PAY_CAT.

    CLEAR: LV_CASH, LV_CREDIT.

    LOOP AT LT_OPD_RFND ASSIGNING FIELD-SYMBOL(<FS_OPD_RFND>).
      LS_RFND-RFND_NO  = <FS_OPD_RFND>-REF.
      LS_RFND-RFND_DT  = <FS_OPD_RFND>-REFUNDDATE.
      LS_RFND-BILL_NO  = <FS_OPD_RFND>-BILL_REF.
      LS_RFND-PAT_NAME = <FS_OPD_RFND>-PAT_NAME.
      LS_RFND-BILL_DT  = <FS_OPD_RFND>-ZDATE.
      LS_RFND-TYPE     = <FS_OPD_RFND>-EITHER.
      LS_RFND-MODE     = <FS_OPD_RFND>-BILL_SETTLE.
      LS_RFND-RFND_AMT = <FS_OPD_RFND>-REFUND_AMOUNT.
      LS_RFND-HOSP_AMT = <FS_OPD_RFND>-AMOUNT.
*LS_RFND-DR_AMT   =<fs_opd_rfnd>-
      LS_RFND-LOGIN_ID = SY-UNAME.

      APPEND LS_RFND TO LT_RFND.
      MOVE-CORRESPONDING LT_RFND TO LS_XML-TABLE_OPD_RFND.
    ENDLOOP.

    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
    DATA(DEMO_MODE) = ABAP_FALSE.

    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
    DATA TPUSER TYPE STRING.
    DATA TPPASSWORD TYPE STRING.

    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
                                  ).

    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.

    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).

    CALL TRANSFORMATION ZYIPD_SPR SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION) =
             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
        (  NAME = 'Authorization' VALUE = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = 'Accept' VALUE = 'application/json' )
        (  NAME = 'token_type' VALUE = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).


        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
        DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).


        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
        DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).

        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
                              ).
        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES_IPD>).
          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_IPD>-NAME I_PATH = <FS_COOKIES_IPD>-PATH I_VALUE = <FS_COOKIES_IPD>-VALUE
                                                         I_DOMAIN = <FS_COOKIES_IPD>-DOMAIN I_EXPIRES = <FS_COOKIES_IPD>-EXPIRES I_SECURE = <FS_COOKIES_IPD>-SECURE ).
        ENDLOOP.
        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).

        "set request method and execute request
        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
        DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
        DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).

      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
        "error handling
    ENDTRY.

    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).

    LOOP AT ITAB INTO DATA(LS_TAB).

      IF SY-TABIX EQ 1.
        SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(W_LEN) = STRLEN( LS_TAB ).
        W_LEN = W_LEN - 1.
*        subtract 1 from W_LEN.
        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION2) =
             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMIS_OPD_PDF' ).

        "create HTTP client by destination
        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          CATCH CX_WEB_HTTP_CLIENT_ERROR.
            "handle exception
        ENDTRY.
        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).


        DATA LR_DATA TYPE REF TO DATA.
        LR_DATA = /UI2/CL_JSON=>GENERATE(
          JSON = LV_RESPONSE2
          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
        ).
        IF LR_DATA IS BOUND.
          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
          __JSON2ABAP(
            EXPORTING
              IR_INPUT_DATA = <DATA>
            CHANGING
              CR_ABAP_DATA = RS_FORM
          ).

        ENDIF.
      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION3) =
             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMIS_OPD_PDF/templates/ZMIS_OPD_PDF' ).

        "create HTTP client by destination
        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
        (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = 'Accept' VALUE = 'application/json' )
        (  NAME = 'Content-Type' VALUE = 'application/json' )
         ) ).

        TRY.
            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_SPR/ZYIPD_SPR"}' ).
          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).

        ENDTRY.
        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
        "error handling
    ENDTRY.


    DATA LR_DATA2 TYPE REF TO DATA.
    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
  JSON = LV_RESPONSE3
  PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
).
    IF LR_DATA2 IS BOUND.
      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2_OPD>).
      __JSON2ABAP(
          EXPORTING
            IR_INPUT_DATA = <DATA2_OPD>
          CHANGING
            CR_ABAP_DATA = RS_TEMPLATE
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).

    TRY.
        CL_FP_ADS_UTIL=>RENDER_PDF(
          EXPORTING
            IV_LOCALE       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            IV_XML_DATA     = LS_OUTPUT
            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
            IS_OPTIONS      = VALUE #(
              TRACE_LEVEL = 2 "Use 0 in production environment
            )
          IMPORTING
            EV_TRACE_STRING = DATA(LV_TRACE)
            EV_PDF          = DATA(LV_PDF)
        ).

      CATCH CX_FP_ADS_UTIL.
        "handle exception
    ENDTRY.

*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_4_PQ(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            EV_PDL          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.

    LS_OPD_PDF-ATTACHMENT = LV_PDF.
    LS_OPD_PDF-MIMETYPE = 'APPLICATION/PDF'.

    CONCATENATE LS_OPD_PDF-MISFRMDATE LS_OPD_PDF-OPDBILL '.PDF' INTO LS_OPD_PDF-FILENAME.

    MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
    ENTITY ZMIS_I_OPD_PDF_HDR
    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
    WITH CORRESPONDING #( LT_OPD_PDF )
    REPORTED DATA(REPORT_PDF)
    FAILED DATA(FAILED_PDF).


*    " Data structure for OPD Receipt table
*    TYPES: BEGIN OF TY_OPD_RCPT_ITEM,
*             RCPT_ID  TYPE STRING,
*             RCPT_DT  TYPE STRING,
*             BILL_NO  TYPE STRING,
*             PAT_NAME TYPE STRING,
*             BILL_DT  TYPE STRING,
*             TYPE     TYPE STRING,
*             MODE     TYPE STRING,
*             DOC_NO   TYPE STRING,
*             RCPT_AMT TYPE STRING,
*             HOSP_AMT TYPE STRING,
*             LOGIN_ID TYPE STRING,
*           END OF TY_OPD_RCPT_ITEM.
*
*    " Data structure for Payment Category table
*    TYPES: BEGIN OF TY_OPD_PAY_CAT_ITEM,
*             PAY_MODE     TYPE STRING,
*             PAY_MODE_AMT TYPE STRING,
*           END OF TY_OPD_PAY_CAT_ITEM.
*
*    " Data structure for Refund table
*    TYPES: BEGIN OF TY_OPD_RFND_ITEM,
*             RFND_NO  TYPE STRING,
*             RFND_DT  TYPE STRING,
*             BILL_NO  TYPE STRING,
*             PAT_NAME TYPE STRING,
*             BILL_DT  TYPE STRING,
*             TYPE     TYPE STRING,
*             MODE     TYPE STRING,
*             RFND_AMT TYPE STRING,
*             HOSP_AMT TYPE STRING,
*             DR_AMT   TYPE STRING,
*             LOGIN_ID TYPE STRING,
*           END OF TY_OPD_RFND_ITEM.
*
*    " Main XML structure
*    TYPES: BEGIN OF TY_FORM_XML,
*             FRM_DT            TYPE STRING,
*             FRM_TIME          TYPE STRING,
*             TO_DT             TYPE STRING,
*             TO_TIME           TYPE STRING,
*             RCVD_BY           TYPE STRING,
*             TABLE_OPD_RCPT    TYPE STANDARD TABLE OF TY_OPD_RCPT_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             TOT_RCPT          TYPE STRING,
*             TOT_HOSP          TYPE STRING,
*             TABLE_OPD_PAY_CAT TYPE STANDARD TABLE OF TY_OPD_PAY_CAT_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             TOT_PAY_MODE_AMT  TYPE STRING,
*             TABLE_OPD_RFND    TYPE STANDARD TABLE OF TY_OPD_RFND_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             TOT_RFND_AMT      TYPE STRING,
*             TOT_HOSP_AMT      TYPE STRING,
*             TOT_DR_AMT        TYPE STRING,
*           END OF TY_FORM_XML.
*
*    DATA: LS_FORM_XML TYPE TY_FORM_XML,
*          LS_OPD_RCPT TYPE TY_OPD_RCPT_ITEM,
*          LS_PAY_CAT  TYPE TY_OPD_PAY_CAT_ITEM,
*          LS_RFND     TYPE TY_OPD_RFND_ITEM.
*
*    " Variables for calculations
*    DATA: LV_TOT_RCPT         TYPE P DECIMALS 2,
*          LV_TOT_HOSP         TYPE P DECIMALS 2,
*          LV_TOT_PAY_MODE_AMT TYPE P DECIMALS 2,
*          LV_TOT_RFND_AMT     TYPE P DECIMALS 2,
*          LV_TOT_HOSP_AMT     TYPE P DECIMALS 2,
*          LV_TOT_DR_AMT       TYPE P DECIMALS 2.
*
*    " Adobe Form structures (from your existing code)
*    TYPES :
*      BEGIN OF TY_SCHEMA_BODY,
*        XSD_SCHEMA  TYPE XSTRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY,
*      BEGIN OF TY_SCHEMA_BODY_IN,
*        XSD_SCHEMA  TYPE STRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY_IN,
*      BEGIN OF TY_TEMPLATE_BODY,
*        XDP_TEMPLATE        TYPE XSTRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY,
*      BEGIN OF TY_TEMPLATE_BODY_IN,
*        XDP_TEMPLATE        TYPE STRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY_IN,
*      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
*      BEGIN OF TY_FORM_BODY,
*        FORM_NAME   TYPE C LENGTH 30,
*        DESCRIPTION TYPE C LENGTH 280,
*        NOTE        TYPE C LENGTH 30,
*      END OF TY_FORM_BODY,
*      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
*      BEGIN OF TY_VERSION_HISTORY,
*        VERSION_OBJECT_ID      TYPE STRING,
*        VERSION_NUMBER         TYPE STRING,
*        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
*        LAST_MODIFICATION_DATE TYPE STRING,
*      END OF TY_VERSION_HISTORY,
*      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.
*
*    DATA: RS_FORM     TYPE TY_FORM_BODY,
*          RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
*
*    " Read your data entities (adjust according to your actual data retrieval)
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR ALL FIELDS WITH
*       CORRESPONDING #( KEYS )
*      RESULT DATA(LT_IPD_RCPT_PDF)
*       FAILED DATA(LT_IPD_RCPT_PDF_FAILED).
*
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR BY \_RCPT_ITEM
*      ALL FIELDS WITH CORRESPONDING #( LT_IPD_RCPT_PDF )
*      RESULT DATA(LT_IPD_RCPT_ITEM_PDF)
*      FAILED DATA(LT_IPD_RCPT_ITEM_PDF_FAILED).
*
*    " Populate header data
*    LS_FORM_XML-FRM_DT = SY-DATUM.
*    LS_FORM_XML-FRM_TIME = SY-UZEIT.
*    LS_FORM_XML-TO_DT = SY-DATUM.
*    LS_FORM_XML-TO_TIME = SY-UZEIT.
*    LS_FORM_XML-RCVD_BY = SY-UNAME.
*
*    " Populate OPD Receipt table data
*    LOOP AT LT_IPD_RCPT_ITEM_PDF ASSIGNING FIELD-SYMBOL(<FS_ITEM>).
**      ls_opd_rcpt-rcpt_id = <fs_item>-.
*      LS_OPD_RCPT-RCPT_DT = <FS_ITEM>-OPDDATE.
*      LS_OPD_RCPT-BILL_NO = <FS_ITEM>-DOCUMENTSNO.
**      ls_opd_rcpt-pat_name = <fs_item>-.
*      LS_OPD_RCPT-BILL_DT = <FS_ITEM>-OPDDATE.
**      ls_opd_rcpt-type = <fs_item>-paymenttype.
*      LS_OPD_RCPT-MODE = <FS_ITEM>-PAYMENTMODE.
*      LS_OPD_RCPT-DOC_NO = <FS_ITEM>-DOCUMENTSNO.
*      LS_OPD_RCPT-RCPT_AMT = <FS_ITEM>-OPDAMOUNT.
*      LS_OPD_RCPT-HOSP_AMT = <FS_ITEM>-OPDAMOUNT.
*      LS_OPD_RCPT-LOGIN_ID = SY-UNAME.
*
*      " Add to totals
*      LV_TOT_RCPT = LV_TOT_RCPT + <FS_ITEM>-OPDAMOUNT.
*      LV_TOT_HOSP = LV_TOT_HOSP + <FS_ITEM>-OPDAMOUNT.
*
*      APPEND LS_OPD_RCPT TO LS_FORM_XML-TABLE_OPD_RCPT.
*      CLEAR LS_OPD_RCPT.
*    ENDLOOP.
*
*    " Populate Payment Category table (group by payment mode)
*    DATA: LT_PAY_MODES TYPE SORTED TABLE OF STRING WITH UNIQUE KEY TABLE_LINE.
*
*    LOOP AT LT_IPD_RCPT_ITEM_PDF ASSIGNING <FS_ITEM>.
*      INSERT <FS_ITEM>-PAYMENTMODE INTO LT_PAY_MODES.
*    ENDLOOP.
*
*    LOOP AT LT_PAY_MODES INTO DATA(LV_PAY_MODE).
*      LS_PAY_CAT-PAY_MODE = LV_PAY_MODE.
*      LS_PAY_CAT-PAY_MODE_AMT = 0.
*
*      LOOP AT LT_IPD_RCPT_ITEM_PDF ASSIGNING <FS_ITEM> WHERE PAYMENTMODE = LV_PAY_MODE.
*        LS_PAY_CAT-PAY_MODE_AMT = LS_PAY_CAT-PAY_MODE_AMT + <FS_ITEM>-OPDAMOUNT.
*      ENDLOOP.
*
*      LV_TOT_PAY_MODE_AMT = LV_TOT_PAY_MODE_AMT + LS_PAY_CAT-PAY_MODE_AMT.
*      APPEND LS_PAY_CAT TO LS_FORM_XML-TABLE_OPD_PAY_CAT.
*      CLEAR LS_PAY_CAT.
*    ENDLOOP.
*
*    " Populate Refund table (add your refund data logic here)
*    " This is a placeholder - replace with your actual refund data retrieval
*    " LOOP AT lt_refund_data ASSIGNING FIELD-SYMBOL(<fs_refund>).
*    "   ls_rfnd-rfnd_no = <fs_refund>-refund_no.
*    "   ls_rfnd-rfnd_dt = <fs_refund>-refund_date.
*    "   ... populate other fields
*    "   lv_tot_rfnd_amt = lv_tot_rfnd_amt + <fs_refund>-refund_amount.
*    "   APPEND ls_rfnd TO ls_form_xml-table_opd_rfnd.
*    " ENDLOOP.
*
*    " Set totals
*    LS_FORM_XML-TOT_RCPT = LV_TOT_RCPT.
*    LS_FORM_XML-TOT_HOSP = LV_TOT_HOSP.
*    LS_FORM_XML-TOT_PAY_MODE_AMT = LV_TOT_PAY_MODE_AMT.
*    LS_FORM_XML-TOT_RFND_AMT = LV_TOT_RFND_AMT.
*    LS_FORM_XML-TOT_HOSP_AMT = LV_TOT_HOSP_AMT.
*    LS_FORM_XML-TOT_DR_AMT = LV_TOT_DR_AMT.
*
*    " Adobe Form service call setup
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES.
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS.
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
*                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' ) ).
*
*    " Create XML for transformation
*    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.
*    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
*
*    " Call your transformation (replace with your actual transformation name)
*    CALL TRANSFORMATION ZYMIS_OPD_RCPT_RFND_PDF SOURCE ROOT = LS_FORM_XML RESULT XML LO_XML_CONV.
*
*    " Get OAuth Token
*    TRY.
*        DATA(LO_HTTP_DESTINATION) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ).
*
*        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = 'basic' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'token_type' VALUE = 'bearer' )
*         ) ).
*
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC(
*          I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*          I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).
*        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
*        DATA(X_CSRF_TOKEN) = HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).
*        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES( ).
*        DATA(HTTP_RESPONSE_BODY) = HTTP_RESPONSE->GET_TEXT( ).
*
*        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                              ( NAME = 'x-csrf-token' VALUE = X_CSRF_TOKEN ) ).
*
*        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES>).
*          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_COOKIE(
*            I_NAME = <FS_COOKIES>-NAME
*            I_PATH = <FS_COOKIES>-PATH
*            I_VALUE = <FS_COOKIES>-VALUE
*            I_DOMAIN = <FS_COOKIES>-DOMAIN
*            I_EXPIRES = <FS_COOKIES>-EXPIRES
*            I_SECURE = <FS_COOKIES>-SECURE ).
*        ENDLOOP.
*
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    " Parse token from response
*    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).
*    LOOP AT ITAB INTO DATA(LS_TAB).
*      IF SY-TABIX EQ 1.
*        SHIFT LS_TAB BY 17 PLACES LEFT.
*        DATA(W_LEN) = STRLEN( LS_TAB ).
*        W_LEN = W_LEN - 1.
*        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
*        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.
*      ENDIF.
*    ENDLOOP.
*
*    " Get Form Information
*    TRY.
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMIS_OPD_PDF' ).
*
*        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ).
*
*        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*         ) ).
*
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR.
*        ENDTRY.
*
*        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).
*
*        DATA LR_DATA TYPE REF TO DATA.
*        LR_DATA = /UI2/CL_JSON=>GENERATE(
*          JSON = LV_RESPONSE2
*          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*        ).
*
*        IF LR_DATA IS BOUND.
*          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
*          __JSON2ABAP(
*            EXPORTING
*              IR_INPUT_DATA = <DATA>
*            CHANGING
*              CR_ABAP_DATA = RS_FORM
*          ).
*        ENDIF.
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*    ENDTRY.
*
*    " Get Template Information
*    TRY.
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMIS_OPD_PDF/templates/ZMIS_OPD_PDF' ).
*
*        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ).
*
*        DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'Content-Type' VALUE = 'application/json' )
*         ) ).
*
*        TRY.
*            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYOPD_RECEIPT_FORM/ZYOPD_RECEIPT_FORM"}' ).
*          CATCH CX_WEB_MESSAGE_ERROR INTO DATA(LX_MSG_ERROR).
*        ENDTRY.
*
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR INTO DATA(LX_HTTPCLNT).
*        ENDTRY.
*
*        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*    ENDTRY.
*
*    " Parse template response
*    DATA LR_DATA2 TYPE REF TO DATA.
*    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
*      JSON = LV_RESPONSE3
*      PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*    ).
*
*    IF LR_DATA2 IS BOUND.
*      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2>).
*      __JSON2ABAP(
*          EXPORTING
*            IR_INPUT_DATA = <DATA2>
*          CHANGING
*            CR_ABAP_DATA = RS_TEMPLATE
*      ).
*    ENDIF.
*
*    " Generate PDF
*    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT( ).
*
*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_PDF(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2
*            )
*          IMPORTING
*            EV_PDF = DATA(LV_PDF)
*            EV_TRACE_STRING = DATA(LV_TRACE)
*        ).
*
*      CATCH CX_FP_ADS_UTIL INTO DATA(LX_FP_ADS_UTIL).
*        DATA(PDF_ERROR) = LX_FP_ADS_UTIL->GET_LONGTEXT( ).
*    ENDTRY.
*
*    " Update entity with PDF
*    LOOP AT LT_IPD_RCPT_PDF ASSIGNING FIELD-SYMBOL(<FS_IPD_RCPT_PDF>).
*      <FS_IPD_RCPT_PDF>-ATTACHMENT = LV_PDF.
*      <FS_IPD_RCPT_PDF>-MIMETYPE = 'APPLICATION/PDF'.
*      CONCATENATE <FS_IPD_RCPT_PDF>-OPDBILL '.PDF' INTO <FS_IPD_RCPT_PDF>-FILENAME.
*    ENDLOOP.
*
*    MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*    ENTITY ZMIS_I_OPD_PDF_HDR
*    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
*    WITH CORRESPONDING #( LT_IPD_RCPT_PDF )
*    REPORTED DATA(REPORT_PDF)
*    FAILED DATA(FAILED_PDF).

  ENDMETHOD.

  METHOD POPULATE_HEADER_AND_ITEMS.
    " Read the current instances with date range
    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
      ENTITY ZMIS_I_OPD_PDF_HDR
      ALL FIELDS
      WITH CORRESPONDING #( KEYS )
      RESULT DATA(LT_HEADER_DATA).

    " Check if we have data to process
    IF LT_HEADER_DATA IS INITIAL.
      RETURN.
    ENDIF.

    " Prepare data for updates and creations
    DATA: LT_HEADER_UPDATE TYPE TABLE FOR UPDATE ZMIS_I_OPD_PDF_HDR,
          LT_RCPT_CREATE   TYPE TABLE FOR CREATE ZMIS_I_OPD_PDF_HDR\_RCPT_ITEM,
          LT_RFND_CREATE   TYPE TABLE FOR CREATE ZMIS_I_OPD_PDF_HDR\_RFND_ITEM.

    " Process each header entry
    LOOP AT LT_HEADER_DATA INTO DATA(LS_HEADER).
      " Skip if date range is not provided
      IF LS_HEADER-MISFRMDATE IS INITIAL OR LS_HEADER-MISTODATE IS INITIAL.
        CONTINUE.
      ENDIF.

      " Generate unique OPD Bill number if not exists
      DATA(LV_OPD_BILL) = LS_HEADER-OPDBILL.
      IF LV_OPD_BILL IS INITIAL.
        LV_OPD_BILL = |OPD{ SY-DATUM }{ SY-UZEIT }{ SY-TABIX }|.
      ENDIF.

      " Fetch Receipt Items based on date range
      SELECT * FROM ZOPD_RCPT_BILL
        WHERE OPDDATE >= @LS_HEADER-MISFRMDATE
          AND OPDDATE <= @LS_HEADER-MISTODATE
          INTO TABLE @DATA(LT_RECEIPT_ITEMS).

      " Fetch Refund Items based on date range
      SELECT *
*             OPD_BILL,
*             PAYER,
*             PAYERUHID,
*             PAYERNAME,
*             PATIENT_ID,
*             PAT_NAME,
*             ZDATE,
*             ZTIME,
*             EITHER,
*             CUKY_FIELD,
*             GROSS_AMOUNT,
*             DISCOUNT,
*             AMOUNT,
*             NET_AMOUNT,
*             REFUND_AMOUNT,
*             REFUNDDATE,
*             REFUNDEDBY,
*             DUE_AMOUNT,
*             RCPT_AMOUNT
        FROM ZOPD_BILL
        WHERE REFUND_AMOUNT > 0
          AND REFUNDDATE >= @LS_HEADER-MISFRMDATE
          AND REFUNDDATE <= @LS_HEADER-MISTODATE
          INTO TABLE @DATA(LT_REFUND_ITEMS).

      " Calculate total amount from receipt items
      DATA(LV_TOTAL_AMOUNT) = REDUCE DECFLOAT34( INIT SUM = 0
                                                FOR ITEM IN LT_RECEIPT_ITEMS
                                                NEXT SUM = SUM + ITEM-OPDAMOUNT ).

      " Populate header fields
      DATA(LS_HEADER_UPDATE) = CORRESPONDING ZMIS_I_OPD_PDF_HDR( LS_HEADER ).
      LS_HEADER_UPDATE-OPDBILL = LV_OPD_BILL.
      LS_HEADER_UPDATE-RCPTNO = |RCPT{ LV_OPD_BILL }|.
      LS_HEADER_UPDATE-RCPTDATE = SY-DATUM.
      LS_HEADER_UPDATE-MISFRMTIME = LS_HEADER-MISFRMTIME.   "'000000'.
      LS_HEADER_UPDATE-MISTOTIME = LS_HEADER-MISTOTIME.     "'235959'.
      LS_HEADER_UPDATE-TOTAMT = LV_TOTAL_AMOUNT.
      LS_HEADER_UPDATE-CUKY = 'INR'.
      LS_HEADER_UPDATE-ZUSER = SY-UNAME.
      LS_HEADER_UPDATE-CRTMSTMP = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ).
      LS_HEADER_UPDATE-ZCREATEDBY = SY-UNAME.
      LS_HEADER_UPDATE-ZCREATEDAT = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ).
      LS_HEADER_UPDATE-ZCHNGDBY = SY-UNAME.
      LS_HEADER_UPDATE-ZLCLLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ).
      LS_HEADER_UPDATE-ZLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ).

      " Add to header update table with proper %control structure
      APPEND VALUE #( %TKY = LS_HEADER-%TKY
                     OPDBILL = LS_HEADER_UPDATE-OPDBILL
                     RCPTNO = LS_HEADER_UPDATE-RCPTNO
                     RCPTDATE = LS_HEADER_UPDATE-RCPTDATE
                     MISFRMTIME = LS_HEADER_UPDATE-MISFRMTIME
                     MISTOTIME = LS_HEADER_UPDATE-MISTOTIME
                     TOTAMT = LS_HEADER_UPDATE-TOTAMT
                     CUKY = LS_HEADER_UPDATE-CUKY
                     ZUSER = LS_HEADER_UPDATE-ZUSER
                     CRTMSTMP = LS_HEADER_UPDATE-CRTMSTMP
                     ZCREATEDBY = LS_HEADER_UPDATE-ZCREATEDBY
                     ZCREATEDAT = LS_HEADER_UPDATE-ZCREATEDAT
                     ZCHNGDBY = LS_HEADER_UPDATE-ZCHNGDBY
                     ZLCLLASTCHANGED = LS_HEADER_UPDATE-ZLCLLASTCHANGED
                     ZLASTCHANGED = LS_HEADER_UPDATE-ZLASTCHANGED
                     %CONTROL = VALUE #( OPDBILL = IF_ABAP_BEHV=>MK-ON
                                        RCPTNO = IF_ABAP_BEHV=>MK-ON
                                        RCPTDATE = IF_ABAP_BEHV=>MK-ON
                                        MISFRMTIME = IF_ABAP_BEHV=>MK-ON
                                        MISTOTIME = IF_ABAP_BEHV=>MK-ON
                                        TOTAMT = IF_ABAP_BEHV=>MK-ON
                                        CUKY = IF_ABAP_BEHV=>MK-ON
                                        ZUSER = IF_ABAP_BEHV=>MK-ON
                                        CRTMSTMP = IF_ABAP_BEHV=>MK-ON
                                        ZCREATEDBY = IF_ABAP_BEHV=>MK-ON
                                        ZCREATEDAT = IF_ABAP_BEHV=>MK-ON
                                        ZCHNGDBY = IF_ABAP_BEHV=>MK-ON
                                        ZLCLLASTCHANGED = IF_ABAP_BEHV=>MK-ON
                                        ZLASTCHANGED = IF_ABAP_BEHV=>MK-ON ) ) TO LT_HEADER_UPDATE.

      " Prepare receipt item data for creation
      DATA(LV_RCPT_COUNTER) = 0.
      SORT LT_RECEIPT_ITEMS BY OPD_BILL SLNO OPDDATE DESCENDING.
      LOOP AT LT_RECEIPT_ITEMS INTO DATA(LS_RECEIPT_ITEM).
        LV_RCPT_COUNTER = LV_RCPT_COUNTER + 1.
        IF LS_RECEIPT_ITEM-SLNO IS INITIAL OR LS_RECEIPT_ITEM-SLNO = 0.
          LS_RECEIPT_ITEM-SLNO = LV_RCPT_COUNTER.
        ENDIF.
        APPEND VALUE #( %TKY = LS_HEADER-%TKY
                       %TARGET = VALUE #( ( %CID = |RCPT{ LV_RCPT_COUNTER }|
                                           OPD_BILL = LV_OPD_BILL
                                           SLNO = LS_RECEIPT_ITEM-SLNO
                                           PAYER = LS_RECEIPT_ITEM-PAYER
                                           PAYERUHID = LS_RECEIPT_ITEM-PAYERUHID
                                           PAYMENTMODE = LS_RECEIPT_ITEM-PAYMENTMODE
                                           OPDAMOUNT = LS_RECEIPT_ITEM-OPDAMOUNT
                                           MARCHANTBANK = LS_RECEIPT_ITEM-MARCHANTBANK
                                           TRACENO = LS_RECEIPT_ITEM-TRACENO
                                           APPROVALCODE = LS_RECEIPT_ITEM-APPROVALCODE
                                           ECSNO = LS_RECEIPT_ITEM-ECSNO
                                           CHEQUENO = LS_RECEIPT_ITEM-CHEQUENO
                                           DOCUMENTSNO = LS_RECEIPT_ITEM-DOCUMENTSNO
                                           OPDDATE = LS_RECEIPT_ITEM-OPDDATE
                                           BANK = LS_RECEIPT_ITEM-BANK
                                           CUKY = LS_RECEIPT_ITEM-CUKY
                                           ZCREATEDBY = SY-UNAME
                                           ZCREATEDAT = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
                                           ZCHNGDBY = SY-UNAME
                                           ZLLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( )
                                           ZLASTCHANGED = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ) ) ) )
               TO LT_RCPT_CREATE.
      ENDLOOP.

      " Prepare refund item data for creation
      DATA(LV_RFND_COUNTER) = 0.
      LOOP AT LT_REFUND_ITEMS INTO DATA(LS_REFUND_ITEM).
        LV_RFND_COUNTER = LV_RFND_COUNTER + 1.

        IF LS_REFUND_ITEM-OPD_BILL IS INITIAL OR LS_REFUND_ITEM-OPD_BILL = 0.
          LS_REFUND_ITEM-OPD_BILL = 'Dummy'.
        ENDIF.

        IF LS_REFUND_ITEM-PAYER IS INITIAL OR LS_REFUND_ITEM-PAYER = 0.
          LS_REFUND_ITEM-PAYER = 'Dummy'.
        ENDIF.

        IF LS_REFUND_ITEM-PAYERUHID IS INITIAL OR LS_REFUND_ITEM-PAYERUHID = 0.
          LS_REFUND_ITEM-PAYERUHID = 'Dummy'.
        ENDIF.
        APPEND VALUE #( %TKY = LS_HEADER-%TKY
                       %TARGET = VALUE #( ( %CID = |RFND{ LV_RFND_COUNTER }|
                                           OPDBILL = LV_OPD_BILL
                                           RFNDNO = |R{ LS_REFUND_ITEM-OPD_BILL }|
                                           PAYER = LS_REFUND_ITEM-PAYER
                                           PAYERUHID = LS_REFUND_ITEM-PAYERUHID
                                           PAYERNAME = LS_REFUND_ITEM-PAYERNAME
                                           PATIENT_ID = LS_REFUND_ITEM-PATIENT_ID
                                           PAT_NAME = LS_REFUND_ITEM-PAT_NAME
                                           ZDATE = LS_REFUND_ITEM-ZDATE
                                           ZTIME = LS_REFUND_ITEM-ZTIME
                                           EITHER = LS_REFUND_ITEM-EITHER
                                           PAYMENTMODE = 'CASH'
                                           CUKY = LS_REFUND_ITEM-CUKY_FIELD
                                           GROSS_AMOUNT = LS_REFUND_ITEM-GROSS_AMOUNT
                                           DISCOUNT = LS_REFUND_ITEM-DISCOUNT
                                           AMOUNT = LS_REFUND_ITEM-AMOUNT
                                           NET_AMOUNT = LS_REFUND_ITEM-NET_AMOUNT
                                           REFUND_AMOUNT = LS_REFUND_ITEM-REFUND_AMOUNT
                                           REFUNDDATE = LS_REFUND_ITEM-REFUNDDATE
                                           REFUNDEDBY = LS_REFUND_ITEM-REFUNDEDBY
                                           DUE_AMOUNT = LS_REFUND_ITEM-DUE_AMOUNT
                                           RCPT_AMOUNT = LS_REFUND_ITEM-RCPT_AMOUNT ) ) )
               TO LT_RFND_CREATE.
      ENDLOOP.

    ENDLOOP.

    " Update header with populated data
    IF LT_HEADER_UPDATE IS NOT INITIAL.
      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
        ENTITY ZMIS_I_OPD_PDF_HDR
        UPDATE FIELDS ( OPDBILL RCPTNO RCPTDATE MISFRMTIME MISTOTIME TOTAMT
                       CUKY ZUSER CRTMSTMP ZCREATEDBY ZCREATEDAT ZCHNGDBY
                       ZLCLLASTCHANGED ZLASTCHANGED )
        WITH LT_HEADER_UPDATE.
    ENDIF.

    " Create receipt items
    IF LT_RCPT_CREATE IS NOT INITIAL.
      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
        ENTITY ZMIS_I_OPD_PDF_HDR
        CREATE BY \_RCPT_ITEM
        FROM LT_RCPT_CREATE.
    ENDIF.

    " Create refund items
    IF LT_RFND_CREATE IS NOT INITIAL.
      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
        ENTITY ZMIS_I_OPD_PDF_HDR
        CREATE BY \_RFND_ITEM
        FROM LT_RFND_CREATE.
    ENDIF.

  ENDMETHOD.

*  METHOD VALIDATE_DATE_RANGE.
*    " Read the current instances
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR
*      FIELDS ( MISFRMDATE MISTODATE )
*      WITH CORRESPONDING #( KEYS )
*      RESULT DATA(LT_HEADER_DATA).
*
*    " Validate date range
*    LOOP AT LT_HEADER_DATA INTO DATA(LS_HEADER).
*      " Skip if dates are not provided
*      IF LS_HEADER-MISFRMDATE IS INITIAL OR LS_HEADER-MISTODATE IS INITIAL.
*        CONTINUE.
*      ENDIF.
*
*      " Check if To Date is greater than From Date
*      IF LS_HEADER-MISTODATE < LS_HEADER-MISFRMDATE.
*        APPEND VALUE #( %TKY = LS_HEADER-%TKY ) TO FAILED-ZMIS_I_OPD_PDF_HDR.
*        APPEND VALUE #( %TKY = LS_HEADER-%TKY
*                       %MSG = NEW_MESSAGE_WITH_TEXT(
*                         SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
*                         TEXT = |To Date cannot be earlier than From Date| ) )
*               TO REPORTED-ZMIS_I_OPD_PDF_HDR.
*      ENDIF.
*
*      " Check if date range is not too wide (optional business rule)
*      DATA(LV_DAYS_DIFF) = LS_HEADER-MISTODATE - LS_HEADER-MISFRMDATE.
*      IF LV_DAYS_DIFF > 31. " More than 31 days
*        APPEND VALUE #( %TKY = LS_HEADER-%TKY
*                       %MSG = NEW_MESSAGE_WITH_TEXT(
*                         SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-WARNING
*                         TEXT = |Date range is wider than 31 days. This may impact performance| ) )
*               TO REPORTED-ZMIS_I_OPD_PDF_HDR.
*      ENDIF.
*    ENDLOOP.
*
*  ENDMETHOD.
*
  METHOD POPULATE_DATA.
    " Manual action to populate data
    " This will trigger the determination logic
    DATA: LT_KEYS TYPE TABLE FOR DETERMINATION ZMIS_I_OPD_PDF_HDR~POPULATE_HEADER_AND_ITEMS.

    " Convert action keys to determination keys
    LOOP AT KEYS INTO DATA(LS_KEY).
      APPEND VALUE #( %TKY = LS_KEY-%TKY ) TO LT_KEYS.
    ENDLOOP.

    " Call the determination method directly
    POPULATE_HEADER_AND_ITEMS( KEYS = LT_KEYS ).

    " Return result
    LOOP AT KEYS INTO LS_KEY.
      APPEND VALUE #( %TKY = LS_KEY-%TKY ) TO RESULT.
    ENDLOOP.
  ENDMETHOD.

  METHOD __JSON2ABAP.
    DATA(LO_INPUT_STRUCT)   = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_STRUCTDESCR=>DESCRIBE_BY_DATA( P_DATA = IR_INPUT_DATA ) ).
    DATA(LO_TARGET_STRUCT)  = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_STRUCTDESCR=>DESCRIBE_BY_DATA( P_DATA = CR_ABAP_DATA ) ).
    LOOP AT LO_INPUT_STRUCT->COMPONENTS ASSIGNING FIELD-SYMBOL(<LS_COMPONENT>).
      IF LINE_EXISTS( LO_TARGET_STRUCT->COMPONENTS[ NAME = <LS_COMPONENT>-NAME ] ).
        ASSIGN COMPONENT <LS_COMPONENT>-NAME OF STRUCTURE IR_INPUT_DATA TO FIELD-SYMBOL(<FIELD_IN_DATA>).
        ASSIGN COMPONENT <LS_COMPONENT>-NAME OF STRUCTURE CR_ABAP_DATA TO FIELD-SYMBOL(<FIELD_OUT_DATA>).
        IF LO_TARGET_STRUCT->COMPONENTS[ NAME = <LS_COMPONENT>-NAME ]-TYPE_KIND = CL_ABAP_TYPEDESCR=>TYPEKIND_XSTRING.
          <FIELD_OUT_DATA> = CL_WEB_HTTP_UTILITY=>DECODE_X_BASE64( <FIELD_IN_DATA>->* ).
        ELSE.
          <FIELD_OUT_DATA> = <FIELD_IN_DATA>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

*  METHOD PopulateItems.
*
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR
*      FIELDS ( Rcptno MisFrmDate MisToDate Zuser ) WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_headers).
*
*    LOOP AT lt_headers INTO DATA(ls_header).
*      " Fetch item data based on header inputs
*      SELECT * FROM ZMIS_I_OPD_PDF_ITM
*        WHERE rec_dt BETWEEN @ls_header-MisFrmDate AND @ls_header-MisToDate
**          AND user_id = @ls_header-UserId
*        INTO TABLE @DATA(lt_items).
*
*      " Prepare item create data
*      DATA(lt_item_create) = VALUE #( FOR ls_item IN lt_items INDEX INTO idx
*        ( %cid = |CID_{ idx }|
*          Rcptno = ls_header-Rcptno
*          Rcptitm = ls_item-item_no  " Adjust based on your data source
*          ZPatientId = ls_item-patient_id
*          BillNo = ls_item-bill_no
*          %control-Rcptitm = if_abap_behv=>mk-on
*          %control-ZPatientId = if_abap_behv=>mk-on
*          %control-BillNo = if_abap_behv=>mk-on
*        ) ).
*
*      MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*        ENTITY ZMIS_I_OPD_PDF_HDR
*        CREATE BY \_item
*        FROM VALUE #( ( %key = ls_header-%key
*                        %target = lt_item_create ) )
*        MAPPED DATA(lt_mapped)
*        FAILED DATA(lt_failed)
*        REPORTED DATA(lt_reported).
*    ENDLOOP.
*  ENDMETHOD.

*  METHOD print_pdf.
*    READ ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR
*      BY \_item
*      ALL FIELDS WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_items).
*
*    " Generate PDF (example placeholder)
*    DATA: pdf_binary TYPE xstring.
*    " Example: Call Adobe Form
*    " CALL FUNCTION 'FP_JOB_OPEN' ...
*    " Pass lt_items to the form and get pdf_binary
*
*    " Update Attachment field
*    DATA(ls_update) = VALUE #( %key = keys[ 1 ]-%key
*                               Attachment = pdf_binary
*                               %control-Attachment = if_abap_behv=>mk-on ).
*
*    MODIFY ENTITIES OF ZMIS_I_OPD_PDF_HDR IN LOCAL MODE
*      ENTITY ZMIS_I_OPD_PDF_HDR
*      UPDATE FIELDS ( Attachment )
*      WITH VALUE #( ( ls_update ) )
*      FAILED DATA(lt_failed)
*      REPORTED DATA(lt_reported).
*
*
*  ENDMETHOD.

*ENDCLASS.
