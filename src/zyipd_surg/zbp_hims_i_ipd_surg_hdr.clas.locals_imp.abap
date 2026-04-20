CLASS LSC_ZHIMS_I_IPD_SURG_HDR DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

    METHODS SAVE_MODIFIED REDEFINITION.

ENDCLASS.

CLASS LSC_ZHIMS_I_IPD_SURG_HDR IMPLEMENTATION.

  METHOD SAVE_MODIFIED.

    DATA: LS_BILL_HEAD_ITEM TYPE ZBILL_HEAD_ITEM.
    DATA: LT_BILL_HEAD_ITEM TYPE TABLE OF ZBILL_HEAD_ITEM.

    DATA(LO_BILLHEAD) = NEW ZCL_ADM_PACK_BILLHEAD_GEN(  ).
    DATA: LT_SURG_HDR_FINAL   TYPE STANDARD TABLE OF ZIPD_SURG_HDR,
          LT_SURG_HDR_UPD     TYPE STANDARD TABLE OF ZIPD_SURG_HDR,
          LT_SURG_MATE_FINAL  TYPE STANDARD TABLE OF ZIPD_SURG_MATE_I,
          LS_SURG_MATE_SINGLE TYPE  ZIPD_SURG_MATE_I,
          LT_SURG_MATE_UPD    TYPE STANDARD TABLE OF ZIPD_SURG_MATE_I,
          LT_DRUG_FINAL       TYPE STANDARD TABLE OF ZIPD_SURG_DRUG_I,
          LS_DRUG_SINGLE      TYPE ZIPD_SURG_DRUG_I,
          LT_DRUG_UPD         TYPE STANDARD TABLE OF ZIPD_SURG_DRUG_I.

    IF CREATE-ZHIMS_I_IPD_SURG_HDR IS NOT INITIAL.
      LT_SURG_HDR_FINAL  = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_HDR ).
    ENDIF.
    IF CREATE-ZHIMS_I_IPD_SURG_MATE_I IS NOT INITIAL.
      LT_SURG_MATE_FINAL = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_MATE_I ).
      LS_SURG_MATE_SINGLE = LT_SURG_MATE_FINAL[ 1 ].
      IF LT_SURG_HDR_FINAL IS NOT INITIAL.
        SELECT * FROM ZIPD_SURG_HDR
        WHERE PATIENTID = @LS_SURG_MATE_SINGLE-PATIENTID
        AND ADMID = @LS_SURG_MATE_SINGLE-ADMID
        INTO TABLE @LT_SURG_HDR_FINAL.
      ENDIF.
    ENDIF.
    IF CREATE-ZHIMS_I_IPD_SURG_DRUG_I IS NOT INITIAL.
      LT_DRUG_FINAL = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_DRUG_I ).
      LS_DRUG_SINGLE = LT_DRUG_FINAL[ 1 ].
      IF LT_SURG_HDR_FINAL IS NOT INITIAL.
        SELECT * FROM ZIPD_SURG_HDR
        WHERE PATIENTID = @LS_DRUG_SINGLE-PATIENTID
        AND ADMID = @LS_DRUG_SINGLE-ADMID
        INTO TABLE @LT_SURG_HDR_FINAL.
      ENDIF.
    ENDIF.
    IF UPDATE-ZHIMS_I_IPD_SURG_HDR IS NOT INITIAL.
      LT_SURG_HDR_FINAL  = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_HDR ).
*      ls_surg_mate_single = lt_surg_mate_final[ 1 ].
*      IF lt_surg_hdr_final IS NOT INITIAL.
*        SELECT * FROM zipd_surg_hdr
*        WHERE patientid = @ls_surg_mate_single-patientid
*        AND admid = @ls_surg_mate_single-admid
*        INTO TABLE @lt_surg_hdr_final.
*      ENDIF.
    ENDIF.
    IF UPDATE-ZHIMS_I_IPD_SURG_MATE_I IS NOT INITIAL.
      LT_SURG_MATE_FINAL = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_MATE_I ).
      LS_SURG_MATE_SINGLE = LT_SURG_MATE_FINAL[ 1 ].
      IF LT_SURG_HDR_FINAL IS NOT INITIAL.
        SELECT * FROM ZIPD_SURG_HDR
        WHERE PATIENTID = @LS_SURG_MATE_SINGLE-PATIENTID
        AND ADMID = @LS_SURG_MATE_SINGLE-ADMID
        INTO TABLE @LT_SURG_HDR_FINAL.
      ENDIF.
    ENDIF.
    IF UPDATE-ZHIMS_I_IPD_SURG_DRUG_I IS NOT INITIAL.
      LT_DRUG_FINAL = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_DRUG_I ).
      LS_DRUG_SINGLE = LT_DRUG_FINAL[ 1 ].
      IF LT_SURG_HDR_FINAL IS NOT INITIAL.
        SELECT * FROM ZIPD_SURG_HDR
        WHERE PATIENTID = @LS_DRUG_SINGLE-PATIENTID
        AND ADMID = @LS_DRUG_SINGLE-ADMID
        INTO TABLE @LT_SURG_HDR_FINAL.
      ENDIF.
    ENDIF.

    IF LT_SURG_HDR_FINAL IS NOT INITIAL.
      DATA(LS_SURG_HDR) = LT_SURG_HDR_FINAL[ 1 ].
      IF LT_SURG_MATE_FINAL IS INITIAL.
        SELECT * FROM ZIPD_SURG_MATE_I
        WHERE PATIENTID = @LS_SURG_HDR-PATIENTID
        AND ADMID = @LS_SURG_HDR-ADMID
        INTO TABLE @LT_SURG_MATE_FINAL.
      ENDIF.
      IF LT_DRUG_FINAL IS INITIAL.
        SELECT * FROM ZIPD_SURG_DRUG_I
        WHERE PATIENTID = @LS_SURG_HDR-PATIENTID
        AND ADMID = @LS_SURG_HDR-ADMID
        INTO TABLE @LT_DRUG_FINAL.
      ENDIF.

      SELECT SINGLE * FROM ZIPD_FBILL_HDR
      WHERE PATIENT_ID = @LS_SURG_HDR-PATIENTID
      AND ADM_ID = @LS_SURG_HDR-ADMID
      INTO @DATA(LS_BILLHDR).
      DATA(LV_IPD_BILL) = LS_BILLHDR-IPD_BILL.
      SELECT SINGLE * FROM ZIPD_ADM
      WHERE PATIENT_ID = @LS_SURG_HDR-PATIENTID
      AND ADM_ID = @LS_SURG_HDR-ADMID
      INTO @DATA(LS_ADMISSION).
      DATA(LV_PATIENT) = LS_ADMISSION-PATIENT_ID.
      DATA(LV_ADM) = LS_ADMISSION-ADM_ID.
      SELECT SINGLE * FROM ZIPD_DISCHARGE
      WHERE ZPATIENTID = @LS_SURG_HDR-PATIENTID
      AND ZADMISSIONID = @LS_SURG_HDR-ADMID
      INTO @DATA(LS_DISCHARGE).

      DATA(TODAY) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).

      DATA: LV_ADMDT TYPE ZIPD_ADM_PACK_HD-DBILLFROM,
            LV_ENDDT TYPE ZIPD_ADM_PACK_HD-DBILLFROM.

      LV_ADMDT = LS_ADMISSION-EFF_DATE.
      IF LS_DISCHARGE-ZEFFECTDT IS NOT INITIAL.
        LV_ENDDT = LS_DISCHARGE-ZEFFECTDT.
      ELSE.
        LV_ENDDT = TODAY.
      ENDIF.
      DATA LT_DATES TYPE ZCL_ADM_PACK_BILLHEAD_GEN=>TT_DATE.
      DATA LT_EXCL_SRVC_DATES TYPE ZCL_ADM_PACK_BILLHEAD_GEN=>TT_DATE. " dates of excluded service
      DATA LT_DATES_DEL TYPE ZCL_ADM_PACK_BILLHEAD_GEN=>TT_DATE.
      DATA LT_DATES_EXCLUDE TYPE ZCL_ADM_PACK_BILLHEAD_GEN=>TT_DATE.

      DATA : LT_IPDADM_BILLHEAD TYPE STANDARD TABLE OF ZIPD_ADM_PACK_DT. " Final bill head for decidng create or update

      DATA : LT_IPDADM_SUBBILLHEAD TYPE STANDARD TABLE OF ZIPD_ADM_BILL_SH. " Final Sub Bill Head for decidng create or update

      DATA : LT_IPDADM_SERVICE TYPE STANDARD TABLE OF ZIPD_ADM_PCK_SRV.

      SELECT * FROM ZIPD_ADM_PACK_HD            "Admission Package
      WHERE PATIENT_ID = @LS_SURG_HDR-PATIENTID
      AND ADM_ID = @LS_BILLHDR-ADM_ID
      INTO TABLE @DATA(LT_ADM_PACK).

      DATA: LOW_DATE  TYPE ZIPD_ADM_PACK_HD-DBILLFROM,
            HIGH_DATE TYPE ZIPD_ADM_PACK_HD-DBILLFROM.

      IF LT_ADM_PACK IS NOT INITIAL.
        SELECT * FROM ZIPD_ADM_BILL_SH
        FOR ALL ENTRIES IN @LT_ADM_PACK
        WHERE PATIENT_ID = @LT_ADM_PACK-PATIENT_ID
        AND ADM_ID = @LT_ADM_PACK-ADM_ID
        APPENDING TABLE @LT_IPDADM_SUBBILLHEAD.

        SELECT * FROM ZIPD_ADM_PACK_DT
        FOR ALL ENTRIES IN @LT_ADM_PACK
        WHERE PATIENT_ID = @LT_ADM_PACK-PATIENT_ID
        AND ADM_ID = @LT_ADM_PACK-ADM_ID
        APPENDING TABLE @LT_IPDADM_BILLHEAD.

        SELECT * FROM ZIPD_ADM_PCK_SRV
        FOR ALL ENTRIES IN @LT_ADM_PACK
        WHERE PATIENT_ID = @LT_ADM_PACK-PATIENT_ID
        AND ADM_ID = @LT_ADM_PACK-ADM_ID
        APPENDING TABLE @LT_IPDADM_SERVICE.
        LOOP AT LT_ADM_PACK INTO DATA(LS_ADM_PACK).
          IF LOW_DATE IS INITIAL.
            LOW_DATE = LV_ENDDT.
          ELSEIF HIGH_DATE IS INITIAL.
            HIGH_DATE = LV_ADMDT.
          ENDIF.

          IF  LS_ADM_PACK-DBILLFROM LT LOW_DATE.
            LOW_DATE = LS_ADM_PACK-DBILLFROM.
          ENDIF.
          IF  LS_ADM_PACK-DBILLTO GT HIGH_DATE.
            HIGH_DATE = LS_ADM_PACK-DBILLTO.
          ENDIF.
          """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          IF LS_ADM_PACK IS NOT INITIAL.
*          DATA(ls_header) = ls_ipdadm_pack.
            IF  LS_ADM_PACK-VALIDFROM LT LOW_DATE.
              LOW_DATE = LS_ADM_PACK-VALIDFROM.
            ENDIF.
            IF  LS_ADM_PACK-VALIDTO GT HIGH_DATE.
              HIGH_DATE = LS_ADM_PACK-VALIDTO.
            ENDIF.

            """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Remaining dates with out package
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            IF LOW_DATE IS NOT INITIAL AND HIGH_DATE IS NOT INITIAL.
              DATA(LT_DATES_TEMP) = LO_BILLHEAD->COLLECTDATE(
                      ADM_DATE = LV_ADMDT
                      DISCHARGE_DATE = LV_ENDDT
                      LOW_DATE = LOW_DATE
                      HIGH_DATE = HIGH_DATE
                              ).
              IF LT_DATES_TEMP IS NOT INITIAL.
                APPEND LINES OF LT_DATES_TEMP TO LT_DATES.
              ENDIF.
              CLEAR: LT_DATES_TEMP[].
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Package included dates
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
              DATA(LT_DATES_EXCLUDE_TEMP) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
                      ADM_DATE = LOW_DATE
                      DISCHARGE_DATE = HIGH_DATE
                              ).
              IF LT_DATES_EXCLUDE_TEMP IS NOT INITIAL.
                APPEND LINES OF LT_DATES_EXCLUDE_TEMP TO LT_DATES_EXCLUDE.
              ENDIF.
              CLEAR: LT_DATES_EXCLUDE_TEMP[].
            ENDIF.
          ENDIF.
          CLEAR: LOW_DATE, HIGH_DATE.
        ENDLOOP.
        SORT: LT_DATES, LT_DATES_EXCLUDE.
        DELETE ADJACENT DUPLICATES FROM LT_DATES.
        DELETE ADJACENT DUPLICATES FROM LT_DATES_EXCLUDE.
        DATA LS_DATE LIKE LINE OF LT_DATES.
        LOOP AT LT_DATES_EXCLUDE INTO DATA(LS_DATE_EXCL_DEL).
          LS_DATE = LS_DATE_EXCL_DEL.
          DELETE LT_DATES WHERE TABLE_LINE = LS_DATE.
          CLEAR: LS_DATE.
        ENDLOOP.
      ELSE.
        LOW_DATE = LV_ENDDT.
        HIGH_DATE = LV_ADMDT.

        LT_DATES = LO_BILLHEAD->COLLECTDATE(
                                              ADM_DATE = LV_ADMDT
                                              DISCHARGE_DATE = LV_ENDDT
                                              LOW_DATE = LOW_DATE
                                              HIGH_DATE = HIGH_DATE ).

      ENDIF.

      IF  LS_ADMISSION IS NOT INITIAL.

        SELECT * FROM ZIPD_SURG_HDR
        WHERE PATIENTID = @LS_SURG_HDR-PATIENTID
        AND ADMID = @LS_SURG_HDR-ADMID
        INTO TABLE @DATA(LT_OLD_SURG).

        SELECT * FROM ZIPD_SURG_MATE_I
        WHERE PATIENTID = @LS_SURG_HDR-PATIENTID
        AND ADMID = @LS_SURG_HDR-ADMID
        INTO TABLE @DATA(LT_OLD_SURG_MATE).

        SELECT * FROM ZIPD_SURG_DRUG_I
        WHERE PATIENTID = @LS_SURG_HDR-PATIENTID
        AND ADMID = @LS_SURG_HDR-ADMID
        INTO TABLE @DATA(LT_OLD_DRUG_ITEM).

*
*
*        DATA(lt_excl_dates) = lo_billhead->collectdate(
*                                                         adm_date = lv_admdt
*                                                         discharge_date = lv_enddt
*                                                         low_date = low_date
*                                                         high_date = high_date ).
*      CHECK lt_excl_dates IS NOT INITIAL.
        IF LT_DATES IS INITIAL.
          IF LOW_DATE = HIGH_DATE AND LV_ADMDT = LV_ENDDT AND LOW_DATE = LV_ADMDT.
            APPEND LOW_DATE TO LT_DATES.
          ENDIF.
        ENDIF.
        DATA LS_INCL_DATES LIKE LINE OF LT_DATES.
        DATA: LT_IPD_TABLE_DUMP TYPE TABLE OF ZIPD_TABLE_DUMP,
              LS_IPD_TABLE_DUMP TYPE ZIPD_TABLE_DUMP.
        DATA: LT_POBH_OT TYPE TABLE OF ZPOBH_OT,
              LS_POBH_OT TYPE ZPOBH_OT.
        DATA: LT_PATBH_OT TYPE TABLE OF ZPATBH_OT,
              LS_PATBH_OT TYPE ZPATBH_OT.

        CLEAR: LS_DATE.
        LOOP AT LT_DATES INTO LS_INCL_DATES.

          LOOP AT LT_SURG_HDR_FINAL INTO DATA(LS_SURG_HDR_FINAL) WHERE SYDATE = LS_INCL_DATES.

            DELETE LT_OLD_SURG
            WHERE PATIENTID = LS_SURG_HDR_FINAL-PATIENTID
            AND ADMID = LS_SURG_HDR_FINAL-ADMID
            AND SYDATE = LS_SURG_HDR_FINAL-SYDATE.

            IF LS_SURG_HDR_FINAL-SURGEON IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_SURG_HDR_FINAL-ADMID
              IV_AMOUNT = LS_SURG_HDR_FINAL-SURGEON
              IV_MTART = 'ZSURGEON'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.

                LS_POBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZSURGEON'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZSURGEON'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_SURG_HDR_FINAL-SURGEON.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_POBH_OT TO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                "Patient Bill """"""""""""""""""""""""""""""""

                LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZSURGEON'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZSURGEON'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_SURG_HDR_FINAL-SURGEON.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_PATBH_OT TO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.

              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_SURG_HDR_FINAL-ANESTHETIST IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_SURG_HDR_FINAL-ADMID
              IV_AMOUNT = LS_SURG_HDR_FINAL-ANESTHETIST
              IV_MTART = 'ZANATHES'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZANATHES'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZANATHES'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_SURG_HDR_FINAL-ANESTHETIST.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_POBH_OT TO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                "Patient Bill """"""""""""""""""""""""""""""""

                LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZANATHES'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZANATHES'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_SURG_HDR_FINAL-ANESTHETIST.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_PATBH_OT TO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.
            ENDIF.

            IF LS_SURG_HDR_FINAL-ASSISTANT IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_SURG_HDR_FINAL-ADMID
              IV_AMOUNT = LS_SURG_HDR_FINAL-ASSISTANT
              IV_MTART = 'ZASSIST'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM
                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZASSIST'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZASSIST'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_SURG_HDR_FINAL-ASSISTANT.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_POBH_OT TO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                "Patient Bill """"""""""""""""""""""""""""""""

                LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZASSIST'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZASSIST'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_SURG_HDR_FINAL-ASSISTANT.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_PATBH_OT TO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_SURG_HDR_FINAL-OTHSPC IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_SURG_HDR_FINAL-ADMID
              IV_AMOUNT = LS_SURG_HDR_FINAL-OTHSPC
              IV_MTART = 'ZOTHSPECI'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).

              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZOTHSPECI'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZOTHSPECI'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_SURG_HDR_FINAL-OTHSPC.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_POBH_OT TO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                "Patient Bill """"""""""""""""""""""""""""""""""""""""
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZOTHSPECI'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZOTHSPECI'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_SURG_HDR_FINAL-OTHSPC.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                APPEND LS_PATBH_OT TO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_SURG_HDR_FINAL-DRUGAMT IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_SURG_HDR_FINAL-ADMID
              IV_AMOUNT = LS_SURG_HDR_FINAL-DRUGAMT
              IV_MTART = 'ZMEDICINE'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM
                ).

*              IF ls_admission-adm_id IS NOT INITIAL.
*                ls_pobh_ot-patientid     = ls_surg_hdr_final-patientid.
*                ls_pobh_ot-ipdbill       = ''.
*                ls_pobh_ot-itmno         = 1.
*                ls_pobh_ot-currentdate   = ls_surg_hdr_final-suredat.
*                SELECT SINGLE Product FROM ZI_ProductStdVH WHERE ProductGroup = 'ZMEDICINE'
*                INTO @ls_pobh_ot-matnr.
*                ls_pobh_ot-matgrp        = 'ZMEDICINE'.
*                ls_pobh_ot-matdesc       = ls_bill_head_item-bill_head.
*                ls_pobh_ot-billhead      = ls_bill_head_item-bill_head.
*                ls_pobh_ot-subbillhead   = ls_bill_head_item-bill_subhead.
*                ls_pobh_ot-admid         = ls_admission-adm_id.
*                ls_pobh_ot-admissiondate = ls_admission-eff_date.
*                ls_pobh_ot-payercat = ls_admission-payer_cat.
*                ls_pobh_ot-payeruhid = ls_admission-payeruhid.
*                ls_pobh_ot-payername = ls_admission-payer.
*                ls_pobh_ot-rate = ls_surg_hdr_final-anesthetist.
*                ls_pobh_ot-cukyfield = 'INR'.
*                APPEND ls_pobh_ot TO lt_pobh_ot.
*                CLEAR ls_pobh_ot.
*              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

          ENDLOOP.

          LOOP AT LT_SURG_MATE_FINAL INTO DATA(LS_SURG_MATE_FINAL) WHERE SYDATE = LS_INCL_DATES.

            DELETE LT_OLD_SURG_MATE
             WHERE ITEMNO = LS_SURG_MATE_FINAL-ITEMNO
             AND PATIENTID = LS_SURG_MATE_FINAL-PATIENTID
             AND ADMID = LS_SURG_MATE_FINAL-ADMID.
*            IF ls_surg_mate_final-otroom IS NOT INITIAL.
*              ls_surg_mate_final-matgrp       = 'ZTHEATRE'.
*            ENDIF.
            LO_BILLHEAD->CREATE_BILL_HEAD(
            EXPORTING
            IV_ADM_ID = LS_SURG_MATE_FINAL-ADMID
            IV_AMOUNT = LS_SURG_MATE_FINAL-RATE
            IV_MTART = LS_SURG_MATE_FINAL-MATGRP
            IMPORTING
            ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM
              ).
            IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
              LS_POBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
              LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
              LS_POBH_OT-ITMNO         = LS_SURG_MATE_FINAL-ITEMNO.
              LS_POBH_OT-CURRENTDATE   = LS_SURG_MATE_FINAL-SYDATE.
*              IF ls_surg_mate_final-otroom IS NOT INITIAL.
*                ls_pobh_ot-matdesc      = ls_surg_mate_final-otroom.
*                ls_pobh_ot-matgrp       = 'ZTHEATRE'.
*                ls_pobh_ot-billhead     = 'OPERATION CHARGES'.
*                ls_pobh_ot-subbillhead  = 'THEATER CHARGES'.
*                ls_pobh_ot-matnr        = '310000001'.
*              ELSE.
              LS_POBH_OT-MATNR         = LS_SURG_MATE_FINAL-MATNR.
              LS_POBH_OT-MATGRP        = LS_SURG_MATE_FINAL-MATGRP.
              LS_POBH_OT-MATDESC       = LS_SURG_MATE_FINAL-MATERIAL.
*              ENDIF.
              LS_POBH_OT-RATE          = LS_SURG_MATE_FINAL-RATE.
              LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.

              LS_POBH_OT-CUKYFIELD = 'INR'.
              APPEND LS_POBH_OT TO LT_POBH_OT.
              CLEAR LS_POBH_OT.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Patient bill """"""""""""""""""""""""""""""""""""""""
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
              LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
              LS_PATBH_OT-ITMNO         = LS_SURG_MATE_FINAL-ITEMNO.
              LS_PATBH_OT-CURRENTDATE   = LS_SURG_MATE_FINAL-SYDATE.
*              IF ls_surg_mate_final-otroom IS NOT INITIAL.
*                ls_patbh_ot-matdesc      = ls_surg_mate_final-otroom.
*                ls_patbh_ot-matgrp       = 'ZTHEATRE'.
*                ls_patbh_ot-billhead     = 'OPERATION CHARGES'.
*                ls_patbh_ot-subbillhead  = 'THEATER CHARGES'.
*                ls_patbh_ot-matnr        = '310000001'.
*              ELSE.
              LS_PATBH_OT-MATNR         = LS_SURG_MATE_FINAL-MATNR.
              LS_PATBH_OT-MATGRP        = LS_SURG_MATE_FINAL-MATGRP.
              LS_PATBH_OT-MATDESC       = LS_SURG_MATE_FINAL-MATERIAL.
*              ENDIF.
              LS_PATBH_OT-RATE          = LS_SURG_MATE_FINAL-RATE.
              LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
*              ls_patbh_ot-rate = ls_surg_hdr_final-.
              LS_PATBH_OT-CUKYFIELD = 'INR'.
              APPEND LS_PATBH_OT TO LT_PATBH_OT.
              CLEAR LS_PATBH_OT.
            ENDIF.
            COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
            CLEAR: LS_BILL_HEAD_ITEM.
          ENDLOOP.
          " drug
          LOOP AT LT_DRUG_FINAL INTO DATA(LS_DRUG_ITEM) WHERE SYDATE = LS_INCL_DATES.
            DELETE LT_OLD_DRUG_ITEM
               WHERE ITEMNO = LS_DRUG_ITEM-ITEMNO
               AND PATIENTID = LS_DRUG_ITEM-PATIENTID
               AND ADMID = LS_DRUG_ITEM-ADMID.
            DATA(LV_DRUG_AMOUNT) = CONV ZAMOUNT( LS_DRUG_ITEM-RATE * LS_DRUG_ITEM-QUAN ).
            LO_BILLHEAD->CREATE_BILL_HEAD(
            EXPORTING
            IV_ADM_ID = LS_DRUG_ITEM-ADMID
            IV_AMOUNT = LV_DRUG_AMOUNT
            IV_MTART = 'ZMEDICINE'
            IMPORTING
            ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM
              ).
            IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
              LS_POBH_OT-PATIENTID     = LS_DRUG_ITEM-PATIENTID.
              LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
*              ls_pobh_ot-itmno         = ls_surg_mate_final-itemno.
              LS_POBH_OT-CURRENTDATE   = LS_DRUG_ITEM-SYDATE.
              LS_POBH_OT-MATNR         = LS_DRUG_ITEM-MATERIAL.
              LS_POBH_OT-MATDESC         = LS_DRUG_ITEM-DRUG.
              LS_POBH_OT-MATGRP        = 'ZMEDICINE'.
*              ls_pobh_ot-matdesc       = ls_surg_mate_final-material.
              LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
              LS_POBH_OT-RATE = LS_DRUG_ITEM-RATE.
              LS_POBH_OT-ZQTY = LS_DRUG_ITEM-QUAN.
              LS_POBH_OT-AMOUNT = LS_BILL_HEAD_ITEM-AMOUNT.
              LS_POBH_OT-CUKYFIELD = 'INR'.
              APPEND LS_POBH_OT TO LT_POBH_OT.
              CLEAR LS_POBH_OT.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Patient bill """"""""""""""""""""""""""""""""""""""""
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              LS_PATBH_OT-PATIENTID     = LS_DRUG_ITEM-PATIENTID.
              LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
*              ls_patbh_ot-itmno         = ls_surg_mate_final-itemno.
              LS_PATBH_OT-CURRENTDATE   = LS_DRUG_ITEM-SYDATE.
              LS_PATBH_OT-MATNR         = LS_DRUG_ITEM-MATERIAL.
              LS_PATBH_OT-MATDESC         = LS_DRUG_ITEM-DRUG.
              LS_PATBH_OT-MATGRP        = 'ZMEDICINE'.
*              ls_patbh_ot-matdesc       = ls_surg_mate_final-material.
              LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
              LS_PATBH_OT-RATE = LS_DRUG_ITEM-RATE.
              LS_PATBH_OT-ZQTY = LS_DRUG_ITEM-QUAN.
              LS_PATBH_OT-AMOUNT = LS_BILL_HEAD_ITEM-AMOUNT.
              LS_PATBH_OT-CUKYFIELD = 'INR'.
              APPEND LS_PATBH_OT TO LT_PATBH_OT.
              CLEAR LS_PATBH_OT.
            ENDIF.
            COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
            CLEAR: LS_BILL_HEAD_ITEM.
          ENDLOOP.
        ENDLOOP.


        " Old Surgery....
        LOOP AT LT_DATES INTO LS_INCL_DATES.
          LOOP AT LT_OLD_SURG INTO DATA(LS_OLD_SURG) WHERE SYDATE = LS_INCL_DATES.

            IF LS_OLD_SURG-SURGEON IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_OLD_SURG-ADMID
              IV_AMOUNT = LS_OLD_SURG-SURGEON
              IV_MTART = 'ZSURGEON'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZSURGEON'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZSURGEON'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT      = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID     = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME     = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE          = LS_OLD_SURG-SURGEON.
                LS_POBH_OT-CUKYFIELD     = 'INR'.
                COLLECT LS_POBH_OT INTO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                """""""""""""""""""""""""""""""""""""""""""""""""""""
                " Patient Bill
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                LS_PATBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZSURGEON'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZSURGEON'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT      = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID     = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME     = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE          = LS_OLD_SURG-SURGEON.
                LS_PATBH_OT-CUKYFIELD     = 'INR'.
                COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_OLD_SURG-ANESTHETIST IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_OLD_SURG-ADMID
              IV_AMOUNT = LS_OLD_SURG-ANESTHETIST
              IV_MTART = 'ZANATHES'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZANATHES'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZANATHES'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_OLD_SURG-ANESTHETIST.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_POBH_OT INTO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                """""""""""""""""""""""""""""""""""""""""""""""""""""
                " Patient Bill
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                LS_PATBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZANATHES'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZANATHES'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_OLD_SURG-ANESTHETIST.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_OLD_SURG-ASSISTANT IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_OLD_SURG-ADMID
              IV_AMOUNT = LS_OLD_SURG-ASSISTANT
              IV_MTART = 'ZASSIST'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZASSIST'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZASSIST'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_OLD_SURG-ASSISTANT.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_POBH_OT INTO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                """""""""""""""""""""""""""""""""""""""""""""""""""""
                " Patient Bill
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                LS_PATBH_OT-PATIENTID     = LS_SURG_HDR_FINAL-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_SURG_HDR_FINAL-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZASSIST'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZASSIST'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_OLD_SURG-ASSISTANT.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_OLD_SURG-OTHSPC IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_OLD_SURG-ADMID
              IV_AMOUNT = LS_OLD_SURG-OTHSPC
              IV_MTART = 'ZOTHSPECI'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
              IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
                LS_POBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_POBH_OT-ITMNO         = 1.
                LS_POBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZOTHSPECI'
                INTO @LS_POBH_OT-MATNR.
                LS_POBH_OT-MATGRP        = 'ZOTHSPECI'.
                LS_POBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_POBH_OT-RATE = LS_OLD_SURG-OTHSPC.
                LS_POBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_POBH_OT INTO LT_POBH_OT.
                CLEAR LS_POBH_OT.
                """""""""""""""""""""""""""""""""""""""""""""""""""""
                " Patient Bill
                """"""""""""""""""""""""""""""""""""""""""""""""""""""
                LS_PATBH_OT-PATIENTID     = LS_OLD_SURG-PATIENTID.
                LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
                LS_PATBH_OT-ITMNO         = 1.
                LS_PATBH_OT-CURRENTDATE   = LS_OLD_SURG-SYDATE.
                SELECT SINGLE PRODUCT FROM ZI_PRODUCTSTDVH WHERE PRODUCTGROUP = 'ZOTHSPECI'
                INTO @LS_PATBH_OT-MATNR.
                LS_PATBH_OT-MATGRP        = 'ZOTHSPECI'.
                LS_PATBH_OT-MATDESC       = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
                LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
                LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
                LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
                LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
                LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
                LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
                LS_PATBH_OT-RATE = LS_OLD_SURG-OTHSPC.
                LS_PATBH_OT-CUKYFIELD = 'INR'.
                COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
                CLEAR LS_PATBH_OT.
              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.

            IF LS_OLD_SURG-DRUGAMT IS NOT INITIAL.

              LO_BILLHEAD->CREATE_BILL_HEAD(
              EXPORTING
              IV_ADM_ID = LS_OLD_SURG-ADMID
              IV_AMOUNT = LS_OLD_SURG-DRUGAMT
              IV_MTART = 'ZMEDICINE'
              IMPORTING
              ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

                ).
*              IF ls_admission-adm_id IS NOT INITIAL.
*                ls_pobh_ot-patientid     = ls_surg_hdr_final-patientid.
*                ls_pobh_ot-ipdbill       = ''.
*                ls_pobh_ot-itmno         = 1.
*                ls_pobh_ot-currentdate   = ls_surg_hdr_final-suredat.
*                SELECT SINGLE Product FROM ZI_ProductStdVH WHERE ProductGroup = 'ZMEDICINE'
*                INTO @ls_pobh_ot-matnr.
*                ls_pobh_ot-matgrp        = 'ZMEDICINE'.
*                ls_pobh_ot-matdesc       = ls_bill_head_item-bill_head.
*                ls_pobh_ot-billhead      = ls_bill_head_item-bill_head.
*                ls_pobh_ot-subbillhead   = ls_bill_head_item-bill_subhead.
*                ls_pobh_ot-admid         = ls_admission-adm_id.
*                ls_pobh_ot-admissiondate = ls_admission-eff_date.
*                ls_pobh_ot-payercat = ls_admission-payer_cat.
*                ls_pobh_ot-payeruhid = ls_admission-payeruhid.
*                ls_pobh_ot-payername = ls_admission-payer.
*                ls_pobh_ot-rate = ls_surg_hdr_final-anesthetist.
*                ls_pobh_ot-cukyfield = 'INR'.
*                APPEND ls_pobh_ot TO lt_pobh_ot.
*                CLEAR ls_pobh_ot.
*              ENDIF.
              COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
              CLEAR: LS_BILL_HEAD_ITEM.

            ENDIF.
          ENDLOOP.

          LOOP AT LT_OLD_SURG_MATE INTO DATA(LS_OLD_SURG_MATE) WHERE SYDATE = LS_INCL_DATES.

            LO_BILLHEAD->CREATE_BILL_HEAD(
            EXPORTING
            IV_ADM_ID = LS_OLD_SURG_MATE-ADMID
            IV_AMOUNT = LS_OLD_SURG_MATE-RATE
            IV_MTART = LS_OLD_SURG_MATE-MATGRP
            IMPORTING
            ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM

              ).
            IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
              LS_POBH_OT-PATIENTID     = LS_OLD_SURG_MATE-PATIENTID.
              LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
              LS_POBH_OT-ITMNO         = LS_OLD_SURG_MATE-ITEMNO.
              LS_POBH_OT-CURRENTDATE   = LS_OLD_SURG_MATE-SYDATE.
*              IF ls_surg_mate_final-otroom IS NOT INITIAL.
*                ls_pobh_ot-matdesc      = ls_old_surg_mate-otroom.
*                ls_pobh_ot-matgrp       = 'ZTHEATRE'.
*                ls_pobh_ot-matnr        = '310000001'.
*                ls_pobh_ot-billhead     = 'OPERATION CHARGES'.
*                ls_pobh_ot-subbillhead  = 'THEATER CHARGES'.
*              ELSE.
              LS_POBH_OT-MATNR         = LS_OLD_SURG_MATE-MATNR.
              LS_POBH_OT-MATGRP        = LS_OLD_SURG_MATE-MATGRP.
              LS_POBH_OT-MATDESC       = LS_OLD_SURG_MATE-MATERIAL.
*              ENDIF.
              LS_POBH_OT-RATE          = LS_OLD_SURG_MATE-RATE.
              LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.

              LS_POBH_OT-CUKYFIELD = 'INR'.
              COLLECT LS_POBH_OT INTO LT_POBH_OT.
              CLEAR LS_POBH_OT.
              """""""""""""""""""""""""""""""""""""""""""""""""""""
              " Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""
              LS_PATBH_OT-PATIENTID     = LS_OLD_SURG_MATE-PATIENTID.
              LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
              LS_PATBH_OT-ITMNO         = LS_OLD_SURG_MATE-ITEMNO.
              LS_PATBH_OT-CURRENTDATE   = LS_OLD_SURG_MATE-SYDATE.
*              IF ls_surg_mate_final-otroom IS NOT INITIAL.  " Comment by Sudipta 15.04.25
*                ls_patbh_ot-matdesc      = ls_old_surg_mate-otroom.
*                ls_patbh_ot-matgrp       = 'ZTHEATRE'.
*                ls_patbh_ot-matnr        = '310000001'.
*                ls_patbh_ot-billhead     = 'OPERATION CHARGES'.
*                ls_patbh_ot-subbillhead  = 'THEATER CHARGES'.
*              ELSE.
              LS_PATBH_OT-MATNR         = LS_OLD_SURG_MATE-MATNR.
              LS_PATBH_OT-MATGRP        = LS_OLD_SURG_MATE-MATGRP.
              LS_PATBH_OT-MATDESC       = LS_OLD_SURG_MATE-MATERIAL.
*              ENDIF.
              LS_PATBH_OT-RATE          = LS_OLD_SURG_MATE-RATE.
              LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_PATBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_PATBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_PATBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
*              ls_patbh_ot-rate = ls_surg_hdr_final-anesthetist.
              LS_PATBH_OT-CUKYFIELD = 'INR'.
              COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
              CLEAR LS_PATBH_OT.
            ENDIF.
            COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
            CLEAR: LS_BILL_HEAD_ITEM.

          ENDLOOP.
          CLEAR: LS_DRUG_ITEM.
          LOOP AT LT_OLD_DRUG_ITEM INTO LS_DRUG_ITEM WHERE SYDATE = LS_INCL_DATES.
*            DELETE lt_old_drug_item
*               WHERE itemno = ls_drug_item-itemno
*               AND patientid = ls_drug_item-patientid
*               AND admid = ls_drug_item-admid.
            DATA(LV_DRUG_AMOUNT2) = CONV ZAMOUNT( LS_DRUG_ITEM-RATE * LS_DRUG_ITEM-QUAN ).
            LO_BILLHEAD->CREATE_BILL_HEAD(
            EXPORTING
            IV_ADM_ID = LS_DRUG_ITEM-ADMID
            IV_AMOUNT = LV_DRUG_AMOUNT2
            IV_MTART = 'ZMEDICINE'
            IMPORTING
            ES_BILL_HEAD_ITEM = LS_BILL_HEAD_ITEM
              ).
            IF LS_ADMISSION-ADM_ID IS NOT INITIAL.
              LS_POBH_OT-PATIENTID     = LS_DRUG_ITEM-PATIENTID.
              LS_POBH_OT-IPDBILL       = LV_IPD_BILL.
*              ls_pobh_ot-itmno         = ls_surg_mate_final-itemno.
              LS_POBH_OT-CURRENTDATE   = LS_DRUG_ITEM-SYDATE.
              LS_POBH_OT-MATNR         = LS_DRUG_ITEM-MATERIAL.
              LS_POBH_OT-MATDESC         = LS_DRUG_ITEM-DRUG.
              LS_POBH_OT-MATGRP        = 'ZMEDICINE'.
*              ls_pobh_ot-matdesc       = ls_surg_mate_final-material.
              LS_POBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_POBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_POBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_POBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_POBH_OT-PAYERCAT = LS_ADMISSION-PAYER_CAT.
              LS_POBH_OT-PAYERUHID = LS_ADMISSION-PAYERUHID.
              LS_POBH_OT-PAYERNAME = LS_ADMISSION-PAYER.
              LS_POBH_OT-RATE      = LS_DRUG_ITEM-RATE.
              LS_POBH_OT-ZQTY      = LS_DRUG_ITEM-QUAN.
              LS_POBH_OT-AMOUNT    = LS_BILL_HEAD_ITEM-AMOUNT.
              LS_POBH_OT-CUKYFIELD = 'INR'.
              COLLECT LS_POBH_OT INTO LT_POBH_OT.
              CLEAR LS_POBH_OT.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Patient bill """"""""""""""""""""""""""""""""""""""""
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              LS_PATBH_OT-PATIENTID     = LS_DRUG_ITEM-PATIENTID.
              LS_PATBH_OT-IPDBILL       = LV_IPD_BILL.
*              ls_patbh_ot-itmno         = ls_surg_mate_final-itemno.
              LS_PATBH_OT-CURRENTDATE   = LS_DRUG_ITEM-SYDATE.
              LS_PATBH_OT-MATNR         = LS_DRUG_ITEM-MATERIAL.
              LS_PATBH_OT-MATDESC         = LS_DRUG_ITEM-DRUG.
              LS_PATBH_OT-MATGRP        = 'ZMEDICINE'.
*              ls_patbh_ot-matdesc       = ls_surg_mate_final-material.
              LS_PATBH_OT-BILLHEAD      = LS_BILL_HEAD_ITEM-BILL_HEAD.
              LS_PATBH_OT-SUBBILLHEAD   = LS_BILL_HEAD_ITEM-BILL_SUBHEAD.
              LS_PATBH_OT-ADMID         = LS_ADMISSION-ADM_ID.
              LS_PATBH_OT-ADMISSIONDATE = LS_ADMISSION-EFF_DATE.
              LS_PATBH_OT-PAYERCAT      = LS_ADMISSION-PAYER_CAT.
              LS_PATBH_OT-PAYERUHID     = LS_ADMISSION-PAYERUHID.
              LS_PATBH_OT-PAYERNAME     = LS_ADMISSION-PAYER.
              LS_PATBH_OT-RATE          = LS_DRUG_ITEM-RATE.
              LS_PATBH_OT-ZQTY          = LS_DRUG_ITEM-QUAN.
              LS_PATBH_OT-AMOUNT        = LS_BILL_HEAD_ITEM-AMOUNT.
              LS_PATBH_OT-CUKYFIELD     = 'INR'.
              COLLECT LS_PATBH_OT INTO LT_PATBH_OT.
              CLEAR LS_PATBH_OT.
            ENDIF.
            COLLECT LS_BILL_HEAD_ITEM INTO LT_BILL_HEAD_ITEM.
            CLEAR: LS_BILL_HEAD_ITEM.
          ENDLOOP.
        ENDLOOP.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded BillHead of OT in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: BILLHEAD_FLG          TYPE ABAP_BOOLEAN,
              LS_IPD_FINAL_BILLHEAD TYPE ZFINALBILLHEAD.
        BILLHEAD_FLG = ABAP_FALSE.
        SELECT * FROM ZPATBH_EXCLUDE
        WHERE PATIENTID = @LS_ADMISSION-PATIENT_ID
        AND IPDBILL = @LV_IPD_BILL
        INTO TABLE @DATA(LT_PATBH_EXCLUDE_OLD).
        SELECT * FROM ZPATBH_EXCLUDE
        WHERE PATIENTID = @LS_ADMISSION-PATIENT_ID
        AND IPDBILL = @LV_IPD_BILL
        INTO TABLE @DATA(LT_POBH_EXCLUDE_OLD).

        DATA: LT_PATBH_EXCLUDE TYPE TABLE OF ZPATBH_EXCLUDE,
              LS_PATBH_EXCLUDE TYPE ZPATBH_EXCLUDE.
        DATA: LT_POBH_EXCLUDE TYPE TABLE OF ZPOBH_EXCLUDE,
              LS_POBH_EXCLUDE TYPE ZPOBH_EXCLUDE.
        DATA(LV_ITEM) = CONV ZITM_NO( '' ).


        IF  LT_IPDADM_BILLHEAD IS NOT INITIAL.
          LOOP AT LT_IPDADM_BILLHEAD INTO DATA(LS_IPDADM_BILLHEAD).
            SELECT SINGLE * FROM ZFINALBILLHEAD
            WHERE BILLHEAD = @LS_IPDADM_BILLHEAD-BILL_HEAD
            INTO @LS_IPD_FINAL_BILLHEAD.
            IF SY-SUBRC = 0.
              DELETE LT_PATBH_EXCLUDE_OLD WHERE BILLHEAD = LS_IPDADM_BILLHEAD-BILL_HEAD.
              DELETE LT_POBH_EXCLUDE_OLD WHERE BILLHEAD = LS_IPDADM_BILLHEAD-BILL_HEAD.
              LOOP AT LT_SURG_HDR_FINAL INTO LS_SURG_HDR_FINAL.
                IF LS_IPD_FINAL_BILLHEAD-BILLHEAD =  'OPERATION CHARGES'.
                  LS_PATBH_EXCLUDE-ADMID = LV_ADM.
                  LS_PATBH_EXCLUDE-IPDBILL = LV_IPD_BILL.
*                  ls_patbh_exclude-itmno = ls_surg_hdr_final-slno.
                  SELECT SINGLE * FROM ZVH_SER_IPD
                  WHERE PRODUCTGROUP = 'ZSURGEON'
                  OR PRODUCTGROUP = 'ZANATHES'
                  OR PRODUCTGROUP = 'ZASSIST'
                  OR PRODUCTGROUP = 'ZOTHSPECI'
                  INTO @DATA(LS_SURG_HDR_MATERIAL).
                  LS_PATBH_EXCLUDE-CURRENTDATE = LS_SURG_HDR_FINAL-SYDATE.
                  LS_PATBH_EXCLUDE-MATNR = LS_SURG_HDR_MATERIAL-MATERIAL.
                  LS_PATBH_EXCLUDE-MATGRP = LS_SURG_HDR_MATERIAL-PRODUCTGROUP.
                  LS_PATBH_EXCLUDE-MATDESC = LS_SURG_HDR_MATERIAL-MATERIALDESCRIPTION.
                  LS_PATBH_EXCLUDE-ADMISSIONDATE = LS_ADMISSION-ADM_DATE.
                  LS_PATBH_EXCLUDE-BILLHEAD = LS_IPD_FINAL_BILLHEAD-BILLHEAD.
                  LS_PATBH_EXCLUDE-SUBBILLHEAD = LS_IPD_FINAL_BILLHEAD-SUBBILLHEAD.
                  LS_PATBH_EXCLUDE-PAYERCAT = LS_ADMISSION-PAYER.
                  LS_PATBH_EXCLUDE-PAYERNAME = LS_ADMISSION-PAYERUHID.
                  LS_PATBH_EXCLUDE-PAYERUHID = LS_ADMISSION-PAYERID.
                  LS_PATBH_EXCLUDE-QUAN = 'EA'.
                  LS_PATBH_EXCLUDE-CUKYFIELD = 'INR'.
                  LS_PATBH_EXCLUDE-ZQTY = 1.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZSURGEON'.
                    LS_PATBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-SURGEON.
                    LS_PATBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-SURGEON.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZANATHES'.
                    LS_PATBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-ANESTHETIST.
                    LS_PATBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-ANESTHETIST.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZASSIST'.
                    LS_PATBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-ASSISTANT.
                    LS_PATBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-ASSISTANT.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZOTHSPECI'.
                    LS_PATBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-OTHSPC.
                    LS_PATBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-OTHSPC.
                  ENDIF.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND LS_PATBH_EXCLUDE TO LT_PATBH_EXCLUDE.
                  CLEAR: LS_PATBH_EXCLUDE.
                  " For Posting Bill
                  LS_POBH_EXCLUDE-ADMID = LV_ADM.
                  LS_POBH_EXCLUDE-IPDBILL = LV_IPD_BILL.
*                  ls_patbh_exclude-itmno = ls_surg_hdr_final-slno.
*                  SELECT SINGLE * FROM zvh_ser_ipd
*                  WHERE ProductGroup = 'ZSURGEON'
*                  OR ProductGroup = 'ZANATHES'
*                  OR ProductGroup = 'ZASSIST'
*                  OR ProductGroup = 'ZOTHSPECI'
*                  INTO @DATA(ls_surg_hdr_material).
                  LS_POBH_EXCLUDE-CURRENTDATE = LS_SURG_HDR_FINAL-SYDATE.
                  LS_POBH_EXCLUDE-MATNR = LS_SURG_HDR_MATERIAL-MATERIAL.
                  LS_POBH_EXCLUDE-MATGRP = LS_SURG_HDR_MATERIAL-PRODUCTGROUP.
                  LS_POBH_EXCLUDE-MATDESC = LS_SURG_HDR_MATERIAL-MATERIALDESCRIPTION.
                  LS_POBH_EXCLUDE-ADMISSIONDATE = LS_ADMISSION-ADM_DATE.
                  LS_POBH_EXCLUDE-BILLHEAD = LS_IPD_FINAL_BILLHEAD-BILLHEAD.
                  LS_POBH_EXCLUDE-SUBBILLHEAD = LS_IPD_FINAL_BILLHEAD-SUBBILLHEAD.
                  LS_POBH_EXCLUDE-PAYERCAT = LS_ADMISSION-PAYER.
                  LS_POBH_EXCLUDE-PAYERNAME = LS_ADMISSION-PAYERUHID.
                  LS_POBH_EXCLUDE-PAYERUHID = LS_ADMISSION-PAYERID.
                  LS_POBH_EXCLUDE-QUAN = 'EA'.
                  LS_POBH_EXCLUDE-CUKYFIELD = 'INR'.
                  LS_POBH_EXCLUDE-ZQTY = 1.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZSURGEON'.
                    LS_POBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-SURGEON.
                    LS_POBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-SURGEON.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZANATHES'.
                    LS_POBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-ANESTHETIST.
                    LS_POBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-ANESTHETIST.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZASSIST'.
                    LS_POBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-ASSISTANT.
                    LS_POBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-ASSISTANT.
                  ENDIF.
                  IF LS_SURG_HDR_MATERIAL-PRODUCTGROUP = 'ZOTHSPECI'.
                    LS_POBH_EXCLUDE-RATE = LS_SURG_HDR_FINAL-OTHSPC.
                    LS_POBH_EXCLUDE-AMOUNT = LS_SURG_HDR_FINAL-OTHSPC.
                  ENDIF.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND LS_POBH_EXCLUDE TO LT_POBH_EXCLUDE.
                  CLEAR: LS_POBH_EXCLUDE.
                ENDIF.
              ENDLOOP.
              " material
              LOOP AT LT_SURG_MATE_FINAL INTO LS_SURG_MATE_FINAL.
                IF LS_IPD_FINAL_BILLHEAD-BILLHEAD =  'OPERATION CHARGES'.
                  LS_PATBH_EXCLUDE-ADMID = LV_ADM.
                  LS_PATBH_EXCLUDE-IPDBILL = LV_IPD_BILL.
*                  ls_patbh_exclude-itmno = ls_surg_hdr_final-slno.
                  SELECT SINGLE * FROM ZVH_SER_IPD
                  WHERE UPPER( MATERIALDESCRIPTION ) = @LS_SURG_MATE_FINAL-MATERIAL
                  INTO @DATA(LS_SURG_MAT_MATERIAL).
                  LS_PATBH_EXCLUDE-CURRENTDATE = LS_SURG_MATE_FINAL-SYDATE.
                  LS_PATBH_EXCLUDE-MATNR       = LS_SURG_MAT_MATERIAL-MATERIAL.
                  LS_PATBH_EXCLUDE-MATGRP      = LS_SURG_MAT_MATERIAL-PRODUCTGROUP.
                  LS_PATBH_EXCLUDE-MATDESC     = LS_SURG_MAT_MATERIAL-MATERIALDESCRIPTION.
                  LS_PATBH_EXCLUDE-ADMISSIONDATE = LS_ADMISSION-ADM_DATE.
                  LS_PATBH_EXCLUDE-BILLHEAD    = LS_IPD_FINAL_BILLHEAD-BILLHEAD.
                  LS_PATBH_EXCLUDE-SUBBILLHEAD = LS_IPD_FINAL_BILLHEAD-SUBBILLHEAD.
                  LS_PATBH_EXCLUDE-PAYERCAT    = LS_ADMISSION-PAYER.
                  LS_PATBH_EXCLUDE-PAYERNAME   = LS_ADMISSION-PAYERUHID.
                  LS_PATBH_EXCLUDE-PAYERUHID   = LS_ADMISSION-PAYERID.
                  LS_PATBH_EXCLUDE-QUAN        = 'EA'.
                  LS_PATBH_EXCLUDE-CUKYFIELD   = 'INR'.
                  LS_PATBH_EXCLUDE-ZQTY        = 1.
                  LS_PATBH_EXCLUDE-RATE        = LS_SURG_MATE_FINAL-RATE.
                  LS_PATBH_EXCLUDE-AMOUNT      = LS_SURG_MATE_FINAL-RATE.
                  LS_POBH_EXCLUDE = CORRESPONDING #( LS_PATBH_EXCLUDE ).
                  APPEND LS_PATBH_EXCLUDE TO LT_PATBH_EXCLUDE.
                  APPEND LS_POBH_EXCLUDE TO LT_POBH_EXCLUDE.
                  CLEAR: LS_POBH_EXCLUDE, LS_PATBH_EXCLUDE.
                ENDIF.
              ENDLOOP.
              " Drug : Con/Dis/Medicine
              LOOP AT LT_DRUG_FINAL INTO LS_DRUG_ITEM.
                IF LS_IPD_FINAL_BILLHEAD-BILLHEAD =  'OPERATION CHARGES'.
                  LS_PATBH_EXCLUDE-ADMID       = LV_ADM.
                  LS_PATBH_EXCLUDE-IPDBILL     = LV_IPD_BILL.
                  LS_PATBH_EXCLUDE-CURRENTDATE = LS_DRUG_ITEM-SYDATE.
                  LS_PATBH_EXCLUDE-MATNR       = LS_DRUG_ITEM-MATERIAL.
                  LS_PATBH_EXCLUDE-MATGRP      = 'ZMEDICINE'.
                  LS_PATBH_EXCLUDE-MATDESC     = LS_DRUG_ITEM-DRUG.
                  LS_PATBH_EXCLUDE-ADMISSIONDATE = LS_ADMISSION-ADM_DATE.
                  LS_PATBH_EXCLUDE-BILLHEAD    = 'OPERATION CHARGES'.
                  LS_PATBH_EXCLUDE-SUBBILLHEAD = 'CONS/ DIS/ MEDICINES'.
                  LS_PATBH_EXCLUDE-PAYERCAT    = LS_ADMISSION-PAYER.
                  LS_PATBH_EXCLUDE-PAYERNAME   = LS_ADMISSION-PAYERUHID.
                  LS_PATBH_EXCLUDE-PAYERUHID   = LS_ADMISSION-PAYERID.
                  LS_PATBH_EXCLUDE-QUAN   = 'EA'.
                  LS_PATBH_EXCLUDE-CUKYFIELD        = 'INR'.
                  LS_PATBH_EXCLUDE-ZQTY        = LS_DRUG_ITEM-QUAN.
                  LS_PATBH_EXCLUDE-RATE        = LS_DRUG_ITEM-RATE.
                  LS_PATBH_EXCLUDE-AMOUNT      = LS_DRUG_ITEM-RATE * LS_PATBH_EXCLUDE-ZQTY.
                  LS_POBH_EXCLUDE = CORRESPONDING #( LS_PATBH_EXCLUDE ).
                  APPEND LS_PATBH_EXCLUDE TO LT_PATBH_EXCLUDE.
                  APPEND LS_POBH_EXCLUDE TO LT_POBH_EXCLUDE.
                  CLEAR: LS_POBH_EXCLUDE, LS_PATBH_EXCLUDE.
                ENDIF.
              ENDLOOP.
            ENDIF.
          ENDLOOP.
        ENDIF.



        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Billhead Calculation
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        LOOP AT LT_BILL_HEAD_ITEM ASSIGNING FIELD-SYMBOL(<FS_BILLHEAD_ITEM>).
          SELECT SINGLE * FROM ZBILL_HEAD_ITEM
          WHERE IPD_BILL = @<FS_BILLHEAD_ITEM>-IPD_BILL
          AND BILL_HEAD = @<FS_BILLHEAD_ITEM>-BILL_HEAD
          AND BILL_SUBHEAD = @<FS_BILLHEAD_ITEM>-BILL_SUBHEAD
          INTO @DATA(LS_BILL_HEAD_ITEM_EXIST).

****************Discount
          SELECT SINGLE DISCOUNT FROM ZBILLHEAD_DISC
         WHERE BILLHEAD = @<FS_BILLHEAD_ITEM>-BILL_HEAD
         AND SUBBILLHEAD = @<FS_BILLHEAD_ITEM>-BILL_SUBHEAD
         AND PAYER = @LS_ADMISSION-PAYER
         AND PAYERUHID = @LS_ADMISSION-PAYERID
         INTO @DATA(LV_DISCOUNT).

          IF LV_DISCOUNT IS INITIAL.
            SELECT SINGLE DISCOUNT FROM ZBILLHEAD_DISC WHERE
            BILLHEAD = @<FS_BILLHEAD_ITEM>-BILL_HEAD
            AND SUBBILLHEAD = @<FS_BILLHEAD_ITEM>-BILL_SUBHEAD
            AND PAYER = @LS_ADMISSION-PAYER
            AND PAYERUHID IS INITIAL
            INTO @LV_DISCOUNT.
          ENDIF.
          IF SY-SUBRC IS INITIAL.
*        this is for update scenario
            <FS_BILLHEAD_ITEM>-ITM_NO = LS_BILL_HEAD_ITEM_EXIST-ITM_NO.
            <FS_BILLHEAD_ITEM>-DISCOUNT_PER = LV_DISCOUNT.
            <FS_BILLHEAD_ITEM>-DISCOUNT_RS = <FS_BILLHEAD_ITEM>-AMOUNT * ( LV_DISCOUNT / 100 ).
            <FS_BILLHEAD_ITEM>-NET_AMOUNT = <FS_BILLHEAD_ITEM>-AMOUNT - <FS_BILLHEAD_ITEM>-DISCOUNT_RS.

          ELSE.
*        this is for create scenario
            IF LV_ITEM IS INITIAL.

              SELECT MAX( ITM_NO ) FROM ZBILL_HEAD_ITEM
              WHERE IPD_BILL = @<FS_BILLHEAD_ITEM>-IPD_BILL
              AND PATIENT_ID = @<FS_BILLHEAD_ITEM>-PATIENT_ID INTO @LV_ITEM.


            ENDIF.

            DATA(LV_ITEM_I) = CONV I( LV_ITEM ).
            LV_ITEM_I += 1.
            LV_ITEM = CONV #( LV_ITEM_I ).
            <FS_BILLHEAD_ITEM>-ITM_NO = LV_ITEM.
            <FS_BILLHEAD_ITEM>-DISCOUNT_PER = LV_DISCOUNT.
            <FS_BILLHEAD_ITEM>-DISCOUNT_RS = <FS_BILLHEAD_ITEM>-AMOUNT * ( LV_DISCOUNT / 100 ).
            <FS_BILLHEAD_ITEM>-NET_AMOUNT = <FS_BILLHEAD_ITEM>-AMOUNT - <FS_BILLHEAD_ITEM>-DISCOUNT_RS.
          ENDIF.
        ENDLOOP.

        MODIFY ZBILL_HEAD_ITEM FROM TABLE @LT_BILL_HEAD_ITEM.
        MODIFY ZIPD_POBILL_HEAD FROM TABLE @LT_BILL_HEAD_ITEM.

        SELECT SUM( NET_AMOUNT ) FROM ZBILL_HEAD_ITEM
        WHERE IPD_BILL = @LS_BILLHDR-IPD_BILL
        AND PATIENT_ID = @LS_ADMISSION-PATIENT_ID
        INTO @DATA(LV_GROSS_AMOUNT).

        DATA : LT_IPD_BILL TYPE TABLE OF ZIPD_FBILL_HDR.

        SELECT SINGLE * FROM ZIPD_FBILL_HDR
        WHERE IPD_BILL EQ @LS_BILLHDR-IPD_BILL
        INTO @DATA(LS_IPD_BILL).

        LS_IPD_BILL-GROSS_AMOUNT =  LV_GROSS_AMOUNT .
        LS_IPD_BILL-BEFR_GROSS_AMOUNT = LV_GROSS_AMOUNT.
        APPEND LS_IPD_BILL TO LT_IPD_BILL.
        CLEAR: LS_IPD_BILL.
        MODIFY ZIPD_FBILL_HDR FROM TABLE @LT_IPD_BILL.

        " Calculating Gross Amount Posting Bill
        SELECT SINGLE IPD_BILL FROM ZIPD_POSTINGBILL
          WHERE PATIENT_ID = @LS_ADMISSION-PATIENT_ID
          AND ADM_ID = @LS_ADMISSION-ADM_ID
          INTO @DATA(LV_POBILL_NO).
        SELECT SUM( NET_AMOUNT ) FROM ZIPD_POBILL_HEAD
        WHERE IPD_BILL = @LV_POBILL_NO
        AND PATIENT_ID = @LS_ADMISSION-PATIENT_ID
        INTO @DATA(LV_POGROSS_AMOUNT).
        DATA : LT_IPD_POBILL TYPE TABLE OF ZIPD_POSTINGBILL.
        SELECT SINGLE * FROM ZIPD_POSTINGBILL
          WHERE IPD_BILL EQ @LV_POBILL_NO
          INTO @DATA(LS_IPD_POBILL).
        LS_IPD_BILL-GROSS_AMOUNT =  LV_POGROSS_AMOUNT .
        LS_IPD_BILL-BEFR_GROSS_AMOUNT =  LV_POGROSS_AMOUNT .
        APPEND LS_IPD_POBILL TO LT_IPD_POBILL.
        CLEAR: LS_IPD_POBILL.
        MODIFY ZIPD_POSTINGBILL FROM TABLE @LT_IPD_POBILL.
        LOOP AT LT_POBH_OT ASSIGNING FIELD-SYMBOL(<FS_POBH_OT>).
          <FS_POBH_OT>-IPDBILL = LV_POBILL_NO.
        ENDLOOP.
        SORT LT_POBH_OT BY CURRENTDATE.
        SELECT * FROM ZPOBH_OT
        WHERE PATIENTID = @LV_PATIENT
        AND ADMID = @LV_ADM
        AND IPDBILL = @LV_POBILL_NO
        INTO TABLE @DATA(LT_POBH_OT_DEL).
        DELETE ZPOBH_OT FROM TABLE @LT_POBH_OT_DEL.
        MODIFY ZPOBH_OT FROM TABLE @LT_POBH_OT.
        " Calculating Gross Amount Patient Bill
        SELECT SINGLE IPD_BILL FROM ZIPD_FBILL_HDR
          WHERE PATIENT_ID = @LS_ADMISSION-PATIENT_ID
          AND ADM_ID = @LS_ADMISSION-ADM_ID
          INTO @DATA(LV_PATBILL_NO).
        SELECT SUM( NET_AMOUNT ) FROM ZBILL_HEAD_ITEM
        WHERE IPD_BILL = @LV_PATBILL_NO
        AND PATIENT_ID = @LS_ADMISSION-PATIENT_ID
        INTO @DATA(LV_PATGROSS_AMOUNT).
        DATA : LT_IPD_PATBILL TYPE TABLE OF ZIPD_FBILL_HDR.
        SELECT SINGLE * FROM ZIPD_FBILL_HDR
          WHERE IPD_BILL EQ @LV_PATBILL_NO
          INTO @DATA(LS_IPD_PATBILL).
        LS_IPD_BILL-GROSS_AMOUNT =  LV_PATGROSS_AMOUNT .
        LS_IPD_BILL-BEFR_GROSS_AMOUNT =  LV_PATGROSS_AMOUNT .
        APPEND LS_IPD_PATBILL TO LT_IPD_PATBILL.
        CLEAR: LS_IPD_PATBILL.
        MODIFY ZIPD_FBILL_HDR FROM TABLE @LT_IPD_PATBILL.
        LOOP AT LT_PATBH_OT ASSIGNING FIELD-SYMBOL(<FS_PATBH_OT>).
          <FS_PATBH_OT>-IPDBILL = LV_PATBILL_NO.
        ENDLOOP.
        SORT LT_PATBH_OT BY CURRENTDATE.
        SELECT * FROM ZPATBH_OT
        WHERE PATIENTID = @LV_PATIENT
        AND ADMID = @LV_ADM
        AND IPDBILL = @LV_PATBILL_NO
        INTO TABLE @DATA(LT_PATBH_OT_DEL).
        DELETE ZPATBH_OT FROM TABLE @LT_PATBH_OT_DEL.
        MODIFY ZPATBH_OT FROM TABLE @LT_PATBH_OT.
        " Change
        SELECT * FROM ZPATBH_EXCLUDE
        WHERE IPDBILL = @LS_IPD_PATBILL-IPD_BILL
        INTO TABLE @DATA(LT_PATBH_EXCLUDE_DEL).
        DELETE ZPATBH_EXCLUDE FROM TABLE @LT_PATBH_EXCLUDE_DEL.
        " Adding old data
        IF LT_PATBH_EXCLUDE_OLD IS NOT INITIAL.
          APPEND LINES OF LT_PATBH_EXCLUDE_OLD TO LT_PATBH_EXCLUDE.
        ENDIF.
        MODIFY ZPATBH_EXCLUDE FROM TABLE @LT_PATBH_EXCLUDE.
      ENDIF.
    ENDIF.

    """"""""""""""""""""""""""" Start of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""""""

    DATA: LT_ZIPD_SURG_HDR    TYPE STANDARD TABLE OF ZIPD_SURG_HDR,
          LT_SURG_HD_LOG      TYPE STANDARD TABLE OF ZIPD_SURG_HD_LOG,
          LS_SURG_HD_LOG      TYPE ZIPD_SURG_HD_LOG,
          LT_ZIPD_SURG_DRUG_I TYPE STANDARD TABLE OF ZIPD_SURG_DRUG_I,
          LT_DRUG_LOG         TYPE STANDARD TABLE OF ZSURG_DRUG_I_LOG,
          LS_DRUG_LOG         TYPE ZSURG_DRUG_I_LOG,
          LT_ZIPD_SURG_MATE_I TYPE STANDARD TABLE OF ZIPD_SURG_MATE_I,
          LT_MATE_LOG         TYPE STANDARD TABLE OF ZSURG_MATE_I_LOG,
          LS_MATE_LOG         TYPE ZSURG_MATE_I_LOG,
          LT_ZIPD_SURG_PRO_I  TYPE STANDARD TABLE OF ZIPD_SURG_PRO_I,
          LT_PRO_LOG          TYPE STANDARD TABLE OF ZSURG_PRO_I_LOG,
          LS_PRO_LOG          TYPE ZSURG_PRO_I_LOG,
          LT_ZIPD_SURG_ROLE_I TYPE STANDARD TABLE OF ZIPD_SURG_ROLE_I,
          LT_ROLE_LOG         TYPE STANDARD TABLE OF ZSURG_ROLE_I_LOG,
          LS_ROLE_LOG         TYPE ZSURG_ROLE_I_LOG.

    DATA: ZTIME TYPE TZNTSTMPS.
    DATA: LV_OBJECT            TYPE C LENGTH 12 VALUE 'ZNR_SURG',
          LV_INTERVAL          TYPE C LENGTH 2 VALUE '1',
          LV_QUANTITY          TYPE N LENGTH 20 VALUE '1',
          LV_YEAR              TYPE N LENGTH 4 VALUE 2025,
          LV_NUMBER            TYPE N LENGTH 20,
          LV_RETURNED_QUANTITY TYPE N LENGTH 20.
    DATA(LO_GET_NUMBER) = CL_NUMBERRANGE_BUFFER=>GET_INSTANCE( ).

*---------------------- CREATE ------------------------
    IF CREATE-ZHIMS_I_IPD_SURG_HDR IS NOT INITIAL.
      LT_ZIPD_SURG_HDR = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_HDR ).
      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR).
      ENDTRY.

      LOOP AT LT_ZIPD_SURG_HDR INTO DATA(LS_ZIPD_SURG_HDR_CREATE).
        GET TIME STAMP FIELD ZTIME.
        CLEAR LS_SURG_HD_LOG.
        MOVE-CORRESPONDING LS_ZIPD_SURG_HDR_CREATE TO LS_SURG_HD_LOG.
        LS_SURG_HD_LOG-LOGID              = LV_NUMBER.
        LS_SURG_HD_LOG-ZCHANGEDBY         = SY-UNAME.
        LS_SURG_HD_LOG-ZCHANGEAT          = ZTIME.
        LS_SURG_HD_LOG-CHANGING_OPERATION = 'CREATE'.
        APPEND LS_SURG_HD_LOG TO LT_SURG_HD_LOG.
      ENDLOOP.
      IF LT_SURG_HD_LOG IS NOT INITIAL.
        INSERT ZIPD_SURG_HD_LOG FROM TABLE @LT_SURG_HD_LOG.
      ENDIF.

      IF CREATE-ZHIMS_I_IPD_SURG_DRUG_I IS NOT INITIAL.
        LT_ZIPD_SURG_DRUG_I = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_DRUG_I ).
        LOOP AT LT_ZIPD_SURG_DRUG_I INTO DATA(LS_ZIPD_SURG_DRUG_I_CREATE).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_DRUG_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_DRUG_I_CREATE TO LS_DRUG_LOG.
          LS_DRUG_LOG-LOGID              = LV_NUMBER.
          LS_DRUG_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_DRUG_LOG-ZCHANGEAT          = ZTIME.
          LS_DRUG_LOG-CHANGING_OPERATION = 'CREATE'.
          APPEND LS_DRUG_LOG TO LT_DRUG_LOG.
        ENDLOOP.
        IF LT_DRUG_LOG IS NOT INITIAL.
          INSERT ZSURG_DRUG_I_LOG FROM TABLE @LT_DRUG_LOG.
        ENDIF.
      ENDIF.

      IF CREATE-ZHIMS_I_IPD_SURG_MATE_I IS NOT INITIAL.
        LT_ZIPD_SURG_MATE_I = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_MATE_I ).
        LOOP AT LT_ZIPD_SURG_MATE_I INTO DATA(LT_ZIPD_SURG_MATE_I_CREATE).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_MATE_LOG.
          MOVE-CORRESPONDING LT_ZIPD_SURG_MATE_I_CREATE TO LS_MATE_LOG.
          LS_MATE_LOG-LOGID              = LV_NUMBER.
          LS_MATE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_MATE_LOG-ZCHANGEAT          = ZTIME.
          LS_MATE_LOG-CHANGING_OPERATION = 'CREATE'.
          APPEND LS_MATE_LOG TO LT_MATE_LOG.
        ENDLOOP.
        IF LT_MATE_LOG IS NOT INITIAL.
          INSERT ZSURG_MATE_I_LOG FROM TABLE @LT_MATE_LOG.
        ENDIF.
      ENDIF.

      IF CREATE-ZHIMS_I_IPD_SURG_PRO_I IS NOT INITIAL.
        LT_ZIPD_SURG_PRO_I = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_PRO_I ).
        LOOP AT LT_ZIPD_SURG_PRO_I INTO DATA(LS_ZIPD_SURG_PRO_I_CREATE).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_PRO_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_PRO_I_CREATE TO LS_PRO_LOG.
          LS_PRO_LOG-LOGID              = LV_NUMBER.
          LS_PRO_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_PRO_LOG-ZCHANGEAT          = ZTIME.
          LS_PRO_LOG-CHANGING_OPERATION = 'CREATE'.
          APPEND LS_PRO_LOG TO LT_PRO_LOG.
        ENDLOOP.
        IF LT_PRO_LOG IS NOT INITIAL.
          INSERT ZSURG_PRO_I_LOG FROM TABLE @LT_PRO_LOG.
        ENDIF.
      ENDIF.

      IF CREATE-ZHIMS_I_IPD_SURG_ROLE_I IS NOT INITIAL.
        LT_ZIPD_SURG_ROLE_I = CORRESPONDING #( CREATE-ZHIMS_I_IPD_SURG_ROLE_I ).
        LOOP AT LT_ZIPD_SURG_ROLE_I INTO DATA(LT_ZIPD_SURG_ROLE_I_CREATE).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_ROLE_LOG.
          MOVE-CORRESPONDING LT_ZIPD_SURG_ROLE_I_CREATE TO LS_ROLE_LOG.
          LS_ROLE_LOG-LOGID              = LV_NUMBER.
          LS_ROLE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_ROLE_LOG-ZCHANGEAT          = ZTIME.
          LS_ROLE_LOG-CHANGING_OPERATION = 'CREATE'.
          APPEND LS_ROLE_LOG TO LT_ROLE_LOG.
        ENDLOOP.
        IF LT_ROLE_LOG IS NOT INITIAL.
          INSERT ZSURG_ROLE_I_LOG FROM TABLE @LT_ROLE_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------- UPDATE ------------------------
    IF UPDATE-ZHIMS_I_IPD_SURG_HDR IS NOT INITIAL.
      LT_ZIPD_SURG_HDR = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_HDR ).
      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR_UPDATE).
      ENDTRY.

      LOOP AT LT_ZIPD_SURG_HDR INTO DATA(LS_ZIPD_SURG_HDR).
        GET TIME STAMP FIELD ZTIME.
        CLEAR LS_SURG_HD_LOG.
        MOVE-CORRESPONDING LS_ZIPD_SURG_HDR TO LS_SURG_HD_LOG.
        LS_SURG_HD_LOG-LOGID              = LV_NUMBER.
        LS_SURG_HD_LOG-ZCHANGEDBY         = SY-UNAME.
        LS_SURG_HD_LOG-ZCHANGEAT          = ZTIME.
        LS_SURG_HD_LOG-CHANGING_OPERATION = 'UPDATE'.
        APPEND LS_SURG_HD_LOG TO LT_SURG_HD_LOG.
      ENDLOOP.
      IF LT_SURG_HD_LOG IS NOT INITIAL.
        INSERT ZIPD_SURG_HD_LOG FROM TABLE @LT_SURG_HD_LOG.
      ENDIF.

      IF UPDATE-ZHIMS_I_IPD_SURG_DRUG_I IS NOT INITIAL.
        LT_ZIPD_SURG_DRUG_I = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_DRUG_I ).
        LOOP AT LT_ZIPD_SURG_DRUG_I INTO DATA(LS_ZIPD_SURG_DRUG_I).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_DRUG_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_DRUG_I TO LS_DRUG_LOG.
          LS_DRUG_LOG-LOGID              = LV_NUMBER.
          LS_DRUG_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_DRUG_LOG-ZCHANGEAT          = ZTIME.
          LS_DRUG_LOG-CHANGING_OPERATION = 'UPDATE'.
          APPEND LS_DRUG_LOG TO LT_DRUG_LOG.
        ENDLOOP.
        IF LT_DRUG_LOG IS NOT INITIAL.
          INSERT ZSURG_DRUG_I_LOG FROM TABLE @LT_DRUG_LOG.
        ENDIF.
      ENDIF.

      IF UPDATE-ZHIMS_I_IPD_SURG_MATE_I IS NOT INITIAL.
        LT_ZIPD_SURG_MATE_I = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_MATE_I ).
        LOOP AT LT_ZIPD_SURG_MATE_I INTO DATA(LS_ZIPD_SURG_MATE_I).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_MATE_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_MATE_I TO LS_MATE_LOG.
          LS_MATE_LOG-LOGID              = LV_NUMBER.
          LS_MATE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_MATE_LOG-ZCHANGEAT          = ZTIME.
          LS_MATE_LOG-CHANGING_OPERATION = 'UPDATE'.
          APPEND LS_MATE_LOG TO LT_MATE_LOG.
        ENDLOOP.
        IF LT_MATE_LOG IS NOT INITIAL.
          INSERT ZSURG_MATE_I_LOG FROM TABLE @LT_MATE_LOG.
        ENDIF.
      ENDIF.

      IF UPDATE-ZHIMS_I_IPD_SURG_PRO_I IS NOT INITIAL.
        LT_ZIPD_SURG_PRO_I = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_PRO_I ).
        LOOP AT LT_ZIPD_SURG_PRO_I INTO DATA(LS_ZIPD_SURG_PRO_I).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_PRO_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_PRO_I TO LS_PRO_LOG.
          LS_PRO_LOG-LOGID              = LV_NUMBER.
          LS_PRO_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_PRO_LOG-ZCHANGEAT          = ZTIME.
          LS_PRO_LOG-CHANGING_OPERATION = 'UPDATE'.
          APPEND LS_PRO_LOG TO LT_PRO_LOG.
        ENDLOOP.
        IF LT_PRO_LOG IS NOT INITIAL.
          INSERT ZSURG_PRO_I_LOG FROM TABLE @LT_PRO_LOG.
        ENDIF.
      ENDIF.

      IF UPDATE-ZHIMS_I_IPD_SURG_ROLE_I IS NOT INITIAL.
        LT_ZIPD_SURG_ROLE_I = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_SURG_ROLE_I ).
        LOOP AT LT_ZIPD_SURG_ROLE_I INTO DATA(LS_ZIPD_SURG_ROLE_I).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_ROLE_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_ROLE_I TO LS_ROLE_LOG.
          LS_ROLE_LOG-LOGID              = LV_NUMBER.
          LS_ROLE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_ROLE_LOG-ZCHANGEAT          = ZTIME.
          LS_ROLE_LOG-CHANGING_OPERATION = 'UPDATE'.
          APPEND LS_ROLE_LOG TO LT_ROLE_LOG.
        ENDLOOP.
        IF LT_ROLE_LOG IS NOT INITIAL.
          INSERT ZSURG_ROLE_I_LOG FROM TABLE @LT_ROLE_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------- DELETE ------------------------
    IF DELETE-ZHIMS_I_IPD_SURG_HDR IS NOT INITIAL.
      LT_ZIPD_SURG_HDR = CORRESPONDING #( DELETE-ZHIMS_I_IPD_SURG_HDR ).
      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR_DEL).
      ENDTRY.

      LOOP AT LT_ZIPD_SURG_HDR INTO DATA(LS_ZIPD_SURG_HDR_DEL).
        GET TIME STAMP FIELD ZTIME.
        CLEAR LS_SURG_HD_LOG.
        MOVE-CORRESPONDING LS_ZIPD_SURG_HDR_DEL TO LS_SURG_HD_LOG.
        LS_SURG_HD_LOG-LOGID              = LV_NUMBER.
        LS_SURG_HD_LOG-ZCHANGEDBY         = SY-UNAME.
        LS_SURG_HD_LOG-ZCHANGEAT          = ZTIME.
        LS_SURG_HD_LOG-CHANGING_OPERATION = 'DELETE'.
        APPEND LS_SURG_HD_LOG TO LT_SURG_HD_LOG.
      ENDLOOP.
      IF LT_SURG_HD_LOG IS NOT INITIAL.
        INSERT ZIPD_SURG_HD_LOG FROM TABLE @LT_SURG_HD_LOG.
      ENDIF.

      IF DELETE-ZHIMS_I_IPD_SURG_DRUG_I IS NOT INITIAL.
        LT_ZIPD_SURG_DRUG_I = CORRESPONDING #( DELETE-ZHIMS_I_IPD_SURG_DRUG_I ).
        LOOP AT LT_ZIPD_SURG_DRUG_I INTO DATA(LS_ZIPD_SURG_DRUG_I_DEL).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_DRUG_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_DRUG_I_DEL TO LS_DRUG_LOG.
          LS_DRUG_LOG-LOGID              = LV_NUMBER.
          LS_DRUG_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_DRUG_LOG-ZCHANGEAT          = ZTIME.
          LS_DRUG_LOG-CHANGING_OPERATION = 'DELETE'.
          APPEND LS_DRUG_LOG TO LT_DRUG_LOG.
        ENDLOOP.
        IF LT_DRUG_LOG IS NOT INITIAL.
          INSERT ZSURG_DRUG_I_LOG FROM TABLE @LT_DRUG_LOG.
        ENDIF.
      ENDIF.

      IF DELETE-ZHIMS_I_IPD_SURG_MATE_I IS NOT INITIAL.
        LT_ZIPD_SURG_MATE_I = CORRESPONDING #( DELETE-ZHIMS_I_IPD_SURG_MATE_I ).
        LOOP AT LT_ZIPD_SURG_MATE_I INTO DATA(LS_ZIPD_SURG_MATE_I_DEL).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_MATE_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_MATE_I_DEL TO LS_MATE_LOG.
          LS_MATE_LOG-LOGID              = LV_NUMBER.
          LS_MATE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_MATE_LOG-ZCHANGEAT          = ZTIME.
          LS_MATE_LOG-CHANGING_OPERATION = 'DELETE'.
          APPEND LS_MATE_LOG TO LT_MATE_LOG.
        ENDLOOP.
        IF LT_MATE_LOG IS NOT INITIAL.
          INSERT ZSURG_MATE_I_LOG FROM TABLE @LT_MATE_LOG.
        ENDIF.
      ENDIF.

      IF DELETE-ZHIMS_I_IPD_SURG_PRO_I IS NOT INITIAL.
        LT_ZIPD_SURG_PRO_I = CORRESPONDING #( DELETE-ZHIMS_I_IPD_SURG_PRO_I ).
        LOOP AT LT_ZIPD_SURG_PRO_I INTO DATA(LS_ZIPD_SURG_PRO_I_DEL).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_PRO_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_PRO_I_DEL TO LS_PRO_LOG.
          LS_PRO_LOG-LOGID              = LV_NUMBER.
          LS_PRO_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_PRO_LOG-ZCHANGEAT          = ZTIME.
          LS_PRO_LOG-CHANGING_OPERATION = 'DELETE'.
          APPEND LS_PRO_LOG TO LT_PRO_LOG.
        ENDLOOP.
        IF LT_PRO_LOG IS NOT INITIAL.
          INSERT ZSURG_PRO_I_LOG FROM TABLE @LT_PRO_LOG.
        ENDIF.
      ENDIF.

      IF DELETE-ZHIMS_I_IPD_SURG_ROLE_I IS NOT INITIAL.
        LT_ZIPD_SURG_ROLE_I = CORRESPONDING #( DELETE-ZHIMS_I_IPD_SURG_ROLE_I ).
        LOOP AT LT_ZIPD_SURG_ROLE_I INTO DATA(LS_ZIPD_SURG_ROLE_I_DEL).
          GET TIME STAMP FIELD ZTIME.
          CLEAR LS_ROLE_LOG.
          MOVE-CORRESPONDING LS_ZIPD_SURG_ROLE_I_DEL TO LS_ROLE_LOG.
          LS_ROLE_LOG-LOGID              = LV_NUMBER.
          LS_ROLE_LOG-ZCHANGEDBY         = SY-UNAME.
          LS_ROLE_LOG-ZCHANGEAT          = ZTIME.
          LS_ROLE_LOG-CHANGING_OPERATION = 'DELETE'.
          APPEND LS_ROLE_LOG TO LT_ROLE_LOG.
        ENDLOOP.
        IF LT_ROLE_LOG IS NOT INITIAL.
          INSERT ZSURG_ROLE_I_LOG FROM TABLE @LT_ROLE_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    """"""""""""""""""""""""""" End of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""""""
  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_ROLE_I DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_ROLE_I~CAL_AMT.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_SURG_ROLE_I RESULT RESULT.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_ROLE_I RESULT RESULT.

    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_ROLE_I RESULT RESULT.

    METHODS CANCELDOCTOR FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_SURG_ROLE_I~CANCELDOCTOR.
    METHODS PROTECT_MANDATORY_ROLES FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_ROLE_I~PROTECT_MANDATORY_ROLES.
    METHODS CHECK_MANDATORY_ROLES FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_ROLE_I~CHECK_MANDATORY_ROLES.
    " RESULT result.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_ROLE_I IMPLEMENTATION.

  METHOD CAL_AMT.

    DATA : IT_SURG TYPE STANDARD TABLE OF ZHIMS_I_IPD_SURG_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID ADMID SYDATE.
    IT_SURG = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID ADMID = ADMID SYDATE = SYDATE ).

    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    EXECUTE CALCULATE_AMOUNT
*    FROM CORRESPONDING #( keys ).
    FROM VALUE #( ( PATIENTID = KEYS[ 1 ]-PATIENTID ) ( ADMID = KEYS[ 1 ]-ADMID ) ( SYDATE = KEYS[ 1 ]-SYDATE )  ).

  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_ROLE_I
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(IT_ROLE).

    LOOP AT IT_ROLE INTO DATA(WA_ROLE).

      SELECT SINGLE * FROM ZIPD_DISCHARGE
         WHERE ZPATIENTID = @WA_ROLE-PATIENTID
         AND ZADMISSIONID = @WA_ROLE-ADMID
         INTO @DATA(LS_DISCHARGE).

      APPEND VALUE #(
        %TKY = WA_ROLE-%TKY

         %ACTION-CANCELDOCTOR  = COND #( WHEN WA_ROLE-CANCEL IS INITIAL
                                       AND LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                       AND WA_ROLE-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
                                       THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                       ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

         %DELETE = COND #(  WHEN WA_ROLE-CANCEL IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

          %UPDATE = COND #(  WHEN WA_ROLE-CANCEL IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

                  ) TO RESULT.
    ENDLOOP.

  ENDMETHOD.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD CANCELDOCTOR.

    TYPES: BEGIN OF TY_TOTAL,
             CANCELAMT TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
             SURGAMT   TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
             ANESAMT   TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
             ASISAMT   TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
             OTHAMT    TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
             CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD,
           END OF TY_TOTAL.
    DATA: LT_TOTAL TYPE TABLE OF TY_TOTAL.

    DATA : CANCEL TYPE ZHIMS_I_IPD_SURG_ROLE_I-CANCEL.
    DATA : CANCEL_RSN TYPE ZHIMS_I_IPD_SURG_ROLE_I-CANCELRSN.
    DATA : REMARKS TYPE ZHIMS_I_IPD_SURG_ROLE_I-REMARKS.

    DATA: LV_NET    TYPE   ZHIMS_I_IPD_SURG_HDR-NETAMT,
          LV_SURG   TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
          LV_ASSIS  TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
          LV_ANES   TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
          LV_OTH    TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
          LV_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    DATA: WA_SURG   TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
          WA_ASSIS  TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
          WA_ANES   TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
          WA_OTH    TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
          WA_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    DATA: LS_SURG  TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
          LS_ASSIS TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
          LS_ANES  TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
          LS_OTH   TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_HDR ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_HDR).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_ROLE_I ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_ROLE).

    DATA(LT_KEYS) = KEYS.

    IF LT_KEYS IS NOT INITIAL.
      DATA(LS_KEY) = LT_KEYS[ 1 ].
      CANCEL = 'CANCEL'.
      CANCEL_RSN = LS_KEY-%PARAM-CANCEL_RESON.
      REMARKS    = LS_KEY-%PARAM-REMARKS.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(TIME_ZONE1) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(SYSTIME1).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO TIME DATA(SYSTIME_LOCAL).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO DATE DATA(VALID_DATE).
      TRY.
          DATA(USERNAME)   = CL_ABAP_CONTEXT_INFO=>GET_USER_DESCRIPTION( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE ZHIMS_I_IPD_SURG_ROLE_I
         UPDATE FIELDS ( CANCEL CANCELRSN REMARKS CANDT CANCELBY )
         WITH VALUE #( FOR LS_ITEM IN IT_ROLE (
                         %KEY = LS_ITEM-%KEY
                         %IS_DRAFT = LS_ITEM-%IS_DRAFT
                         CANCEL = CANCEL
                         CANCELRSN   = CANCEL_RSN
                         REMARKS   = REMARKS
                         CANDT = VALID_DATE
                         CANCELBY = USERNAME
                     %CONTROL = VALUE #(
                    CANCEL    = IF_ABAP_BEHV=>MK-ON
                    CANCELRSN   = IF_ABAP_BEHV=>MK-ON
                    REMARKS   = IF_ABAP_BEHV=>MK-ON
                    CANDT    = IF_ABAP_BEHV=>MK-ON
                    CANCELBY = IF_ABAP_BEHV=>MK-ON

                   ) ) )
                   FAILED DATA(CAN_FAILED)
                   REPORTED DATA(CAN_REPORTED) .

    ENDIF.

    SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @DATA(IT_VH).
    SORT: IT_VH BY VALUE_POSITION.
*it_vh[ 1 ]-text
    DATA(SURGENT) = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
    DATA(ANTH) = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
    DATA(ASSI) = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
    DATA(OTH) = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
    DATA(PEAD) = TO_UPPER( IT_VH[ 5 ]-TEXT ).
    DATA(CARD) = TO_UPPER( IT_VH[ 6 ]-TEXT ).
    DATA(TRAN) = TO_UPPER( IT_VH[ 7 ]-TEXT ).

    LOOP AT IT_HDR INTO DATA(LS_HDR).
      LOOP AT IT_ROLE INTO DATA(LS_ROLE).
        IF CANCEL IS NOT INITIAL.
          IF LS_ROLE-ROLEPL = SURGENT .
            LV_SURG = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = ANTH.
            LV_ANES = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = ASSI.
            LV_ASSIS = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = OTH.
            LV_OTH = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = PEAD.
            LV_OTH = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = CARD.
            LV_OTH = LS_ROLE-FEES.
          ELSEIF LS_ROLE-ROLEPL = TRAN.
            LV_OTH = LS_ROLE-FEES.
          ENDIF.

          APPEND VALUE #(
                            SURGAMT = LV_SURG
                            ANESAMT = LV_ANES
                            ASISAMT = LV_ASSIS
                            OTHAMT  = LV_OTH
                            CUKY = 'INR'  )
              TO LT_TOTAL.
*
          CLEAR: LV_SURG, LV_ANES, LV_ASSIS, LV_OTH.
*
          LOOP AT LT_TOTAL INTO DATA(LS_TOTAL).
            WA_SURG += LS_TOTAL-SURGAMT.
            WA_ANES += LS_TOTAL-ANESAMT.
            WA_ASSIS += LS_TOTAL-ASISAMT.
            WA_OTH += LS_TOTAL-OTHAMT.
          ENDLOOP.
*
          LS_SURG = LS_HDR-SURGEON - WA_SURG.
          LS_ANES = LS_HDR-ANESTHETIST - WA_ANES.
          LS_ASSIS = LS_HDR-ASSISTANT - WA_ASSIS.
          LS_OTH = LS_HDR-OTHSPC - WA_OTH.
          LV_CANCEL = WA_SURG + WA_ANES + WA_ASSIS + WA_OTH.
          LV_NET = LS_HDR-NETAMT - LV_CANCEL.

        ENDIF.
*      ENDLOOP.
*    ENDLOOP.

        MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_SURG_HDR
        UPDATE FIELDS ( SURGEON ANESTHETIST ASSISTANT OTHSPC NETAMT CANCELAMT )
        WITH VALUE #(  (
                             %KEY        = LS_HDR-%KEY
                             %IS_DRAFT   = LS_HDR-%IS_DRAFT
                             SURGEON     = LS_SURG
                             ANESTHETIST = LS_ANES
                             ASSISTANT   = LS_ASSIS
                             OTHSPC      = LS_OTH
                             NETAMT      = LV_NET
                             CANCELAMT   = LV_CANCEL

                         %CONTROL = VALUE #(
                        SURGEON     = IF_ABAP_BEHV=>MK-ON
                        ANESTHETIST = IF_ABAP_BEHV=>MK-ON
                        ASSISTANT   = IF_ABAP_BEHV=>MK-ON
                        OTHSPC      = IF_ABAP_BEHV=>MK-ON
                        NETAMT      = IF_ABAP_BEHV=>MK-ON
                        CANCELAMT   = IF_ABAP_BEHV=>MK-ON

                        ) ) )
                       FAILED DATA(FAILED_ERROR)
                       REPORTED DATA(REPORTED_ERROR) .

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD PROTECT_MANDATORY_ROLES.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
      ENTITY  ZHIMS_I_IPD_SURG_ROLE_I ALL FIELDS WITH
      CORRESPONDING #( KEYS )
      RESULT DATA(LT_ROLE).

    LOOP AT LT_ROLE INTO DATA(LS_ROLE).

      IF LS_ROLE-ROLEPL = 'SURGEON'
      OR LS_ROLE-ROLEPL = 'ANAESTHESIST'.

        APPEND VALUE #(
          %TKY = LS_ROLE-%TKY
           %MSG = NEW_MESSAGE_WITH_TEXT(
          SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
          TEXT     = |Mandatory role { LS_ROLE-ROLEPL } cannot be deleted.|
        )
        ) TO REPORTED-ZHIMS_I_IPD_SURG_ROLE_I.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD CHECK_MANDATORY_ROLES.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_SURG_HDR
        ALL FIELDS WITH CORRESPONDING #( KEYS )
        RESULT DATA(LT_HEADER).

    IF LT_HEADER IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_SURG_HDR BY \_ROLE
        ALL FIELDS
        WITH CORRESPONDING #( KEYS )
        RESULT DATA(LT_ROLE).

      DATA LV_SURGEON     TYPE ABAP_BOOL VALUE ABAP_FALSE.
      DATA LV_ANESTHETIST TYPE ABAP_BOOL VALUE ABAP_FALSE.

      READ TABLE LT_ROLE INTO DATA(LT_ROLE_SURG) WITH KEY ROLEPL = 'SURGEON'.
      IF LT_ROLE_SURG IS INITIAL.   "Not Found
        LV_SURGEON = ABAP_TRUE.
      ELSE.
        LV_SURGEON = ABAP_FALSE.
      ENDIF.

      READ TABLE LT_ROLE INTO DATA(LT_ROLE_ANES) WITH KEY ROLEPL = 'ANAESTHESIST'. "'ANAESTHETIST'.
      IF LT_ROLE_ANES IS INITIAL.   "Not Found
        LV_ANESTHETIST = ABAP_TRUE.
      ELSE.
        LV_ANESTHETIST = ABAP_FALSE.
      ENDIF.

      LOOP AT LT_ROLE INTO DATA(LS_ROLE).

        IF LS_ROLE-ROLEPL = 'SURGEON'
        OR LS_ROLE-ROLEPL = 'ANAESTHESIST'.

          IF LS_ROLE-HOSDOC IS INITIAL.

            " 1️⃣ User-friendly error message
            APPEND VALUE #(
              %TKY = LS_ROLE-%TKY
              %MSG = NEW_MESSAGE_WITH_TEXT(
              SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
              TEXT     = |Hospital Doctor is mandatory for { LS_ROLE-ROLEPL } role.|
            )
*            %MSG = NEW_MESSAGE(
*              ID       = 'ZROLEPLAY'
*              NUMBER   = '002'
*              SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
*              V1       = LS_ROLE-ROLEPL
*            )
              %ELEMENT-HOSDOC = IF_ABAP_BEHV=>MK-ON   " 👈 THIS enables navigation
            ) TO REPORTED-ZHIMS_I_IPD_SURG_ROLE_I.

            " 2️⃣ Block Save
            APPEND VALUE #(
              %TKY = LS_ROLE-%TKY
            ) TO FAILED-ZHIMS_I_IPD_SURG_ROLE_I.

          ENDIF.

        ENDIF.

      ENDLOOP.

      " Hard stop if any mandatory role missing
      IF LV_SURGEON = ABAP_TRUE.

        APPEND VALUE #(
          %MSG = NEW_MESSAGE_WITH_TEXT(
              SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
              TEXT     = |A SURGEON is required in Roleplay.|
            )
        ) TO REPORTED-ZHIMS_I_IPD_SURG_HDR.

        APPEND VALUE #(
            %TKY = LS_ROLE-%TKY
          ) TO FAILED-ZHIMS_I_IPD_SURG_ROLE_I.

      ENDIF.

      IF LV_ANESTHETIST = ABAP_TRUE.

        APPEND VALUE #(
        %MSG = NEW_MESSAGE_WITH_TEXT(
              SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
              TEXT     = |An ANAESTHETIST is required in Roleplay.|
            )
      ) TO REPORTED-ZHIMS_I_IPD_SURG_HDR.

        APPEND VALUE #(
            %TKY = LS_ROLE-%TKY
          ) TO FAILED-ZHIMS_I_IPD_SURG_ROLE_I.

      ENDIF.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_MATE_I DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_MATE_I~CAL_AMT.
    METHODS BOOKOTROOM FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_MATE_I~BOOKOTROOM.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_SURG_MATE_I RESULT RESULT.
    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_MATE_I RESULT RESULT.

    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_MATE_I RESULT RESULT.

    METHODS CANCELOT FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_SURG_MATE_I~CANCELOT.


ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_MATE_I IMPLEMENTATION.

  METHOD CAL_AMT.

    DATA : IT_SURG TYPE STANDARD TABLE OF ZHIMS_I_IPD_SURG_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID ADMID SYDATE.
    IT_SURG = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID ADMID = ADMID SYDATE = SYDATE ).

    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    EXECUTE CALCULATE_AMOUNT
    FROM VALUE #( ( PATIENTID = KEYS[ 1 ]-PATIENTID ) ( ADMID = KEYS[ 1 ]-ADMID ) ( SYDATE = KEYS[ 1 ]-SYDATE )  ).
*    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD BOOKOTROOM.

    DATA REPORT_ERROR LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_MATE_I.
    DATA FAILED_ERROR LIKE LINE OF FAILED-ZHIMS_I_IPD_SURG_MATE_I.

    DATA: LV_SDATE TYPE ZHIMS_I_IPD_SURG_HDR-SURSDAT,
          LV_EDATE TYPE ZHIMS_I_IPD_SURG_HDR-SUREDAT,
          LV_STIME TYPE ZHIMS_I_IPD_SURG_HDR-SURSTIME,
          LV_ETIME TYPE ZHIMS_I_IPD_SURG_HDR-SURETIME.
    DATA ERROR_NAME TYPE SXCO_AD_OBJECT_NAME.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_SURG_HDR).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_MATE_I ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_SURG_OT).


*    LOOP AT it_surg_ot INTO DATA(ls_ot).
*      IF ls_ot-Otroom IS NOT INITIAL.

*************************************************************************************************
    LOOP AT IT_SURG_OT INTO DATA(LS_OT_ITEM).
      IF ( LS_OT_ITEM-OTROOM IS NOT INITIAL ) AND ( LS_OT_ITEM-CANCEL IS INITIAL ).

        SELECT * FROM ZIPD_SURG_MATE_I
        WHERE SYDATE = @LS_OT_ITEM-SYDATE
        AND OTROOM IS NOT INITIAL
        AND CANCEL IS INITIAL
        INTO TABLE @DATA(LT_OT).
        SORT LT_OT BY SYDATE.

        LOOP AT LT_OT INTO DATA(LS_OT).
*          READ TABLE lt_ot INTO DATA(wa_ot) WITH KEY sydate = ls_ot-sydate  Otroom = ls_ot-Otroom BINARY SEARCH.

          IF LS_OT-SURSDAT EQ LS_OT_ITEM-SURSDAT AND LS_OT-SUREDAT EQ LS_OT_ITEM-SUREDAT.
*            IF ( ls_ot-surstime GE ls_ot_item-surstime AND ls_ot-suretime LE ls_ot_item-suretime )
*               OR ( ls_ot-surstime LT ls_ot_item-surstime AND ls_ot-suretime LT ls_ot_item-suretime )
*               OR ( ls_ot-surstime GT ls_ot_item-surstime AND ls_ot-suretime GT ls_ot_item-suretime )
*               OR ( ls_ot-surstime LT ls_ot_item-surstime AND ls_ot-suretime GT ls_ot_item-suretime ).
            IF ( LS_OT_ITEM-SURSTIME BETWEEN LS_OT-SURSTIME AND LS_OT-SURETIME OR LS_OT_ITEM-SURETIME BETWEEN LS_OT-SURSTIME AND LS_OT-SURETIME
            OR LS_OT-SURSTIME BETWEEN LS_OT_ITEM-SURSTIME AND LS_OT_ITEM-SURETIME )
                AND LS_OT_ITEM-OTROOM = LS_OT-OTROOM.

              FAILED_ERROR-%KEY = LS_OT_ITEM-%KEY.
              REPORT_ERROR-%ELEMENT-%FIELD-OTROOM = IF_ABAP_BEHV=>MK-ON.
              ERROR_NAME =  'OT Room'.
              DATA(ERROR_LABEL) = CONV STRING( '' ).
              TRY.
                  ERROR_LABEL = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |OTROOM| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
                CATCH CX_ROOT.
                  ERROR_LABEL = ERROR_NAME.
              ENDTRY.
              REPORT_ERROR-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                           SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                                           TEXT       = |{ LS_OT-OTROOM } Assign with the given date | ).
              APPEND REPORT_ERROR  TO REPORTED-ZHIMS_I_IPD_SURG_MATE_I.
              CLEAR: REPORT_ERROR.
              APPEND FAILED_ERROR TO FAILED-ZHIMS_I_IPD_SURG_MATE_I.
              CLEAR: FAILED_ERROR.

            ENDIF.
          ENDIF.
        ENDLOOP.

      ENDIF.
    ENDLOOP.

************************************************************************************************

*        SELECT * FROM zipd_surg_mate_i WHERE sydate EQ @ls_ot-Sursdat INTO TABLE @DATA(lt_ot).
*        SORT lt_ot BY sydate.
*
*        SELECT SINGLE otroom FROM zipd_surg_mate_i WHERE Sursdat = @ls_ot-Sursdat AND suredat = @ls_ot-Suredat
*        AND surstime LE @ls_ot-Surstime AND suretime GE @ls_ot-Suretime AND Otroom EQ @ls_ot-Otroom INTO @DATA(ot_room).

*        READ TABLE lt_ot INTO DATA(wa_ot) WITH KEY sydate = ls_ot-sydate  Otroom = ls_ot-Otroom BINARY SEARCH.
*
*        IF wa_ot-Sursdat GE ls_ot-Sursdat AND wa_ot-suredat LE ls_ot-Suredat
*          AND wa_ot-surstime GE ls_ot-Surstime AND wa_ot-suretime LE ls_ot-Suretime AND ls_ot-Otroom EQ ls_ot-Otroom.

*    failed_error-%key = ls_ot-%key.
*    report_error-%element-%field-Otroom = if_abap_behv=>mk-on.
*    error_name =  'OT Room'.
*    DATA(error_label) = CONV string( '' ).
*    TRY.
*        error_label = xco_cp_abap_repository=>object->dtel->for( |OTROOM| )->content( )->get_heading_field_label(  )-text.
*      CATCH cx_root.
*        error_label = error_name.
*    ENDTRY.
*    report_error-%msg = new_message_with_text(
*                                                 severity = if_abap_behv_message=>severity-error
*                                                 text       = |{ ot_room } Assign with the given date | ).
*    APPEND report_error  TO reported-zhims_i_ipd_surg_mate_i.
*    CLEAR: report_error.
*    APPEND failed_error TO failed-zhims_i_ipd_surg_mate_i.
*    CLEAR: failed_error.
*  ENDIF.

*    ENDIF.

*ENDLOOP.

  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_MATE_I ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_SURG_MATE).

    LOOP AT IT_SURG_MATE INTO DATA(LS_SURG_MATE).

      SELECT SINGLE * FROM ZIPD_DISCHARGE
         WHERE ZPATIENTID = @LS_SURG_MATE-PATIENTID
         AND ZADMISSIONID = @LS_SURG_MATE-ADMID
         INTO @DATA(LS_DISCHARGE).

      APPEND VALUE #(
          %TKY = LS_SURG_MATE-%TKY


          %FIELD-SURSDAT = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
                                         THEN IF_ABAP_BEHV=>FC-F-MANDATORY
                                         ELSE IF_ABAP_BEHV=>FC-F-READ_ONLY )

          %FIELD-SURSTIME = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
                                         THEN IF_ABAP_BEHV=>FC-F-MANDATORY
                                         ELSE IF_ABAP_BEHV=>FC-F-READ_ONLY )

          %FIELD-SUREDAT = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
                                         THEN IF_ABAP_BEHV=>FC-F-MANDATORY
                                         ELSE IF_ABAP_BEHV=>FC-F-READ_ONLY )

          %FIELD-SURETIME = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
                                         THEN IF_ABAP_BEHV=>FC-F-MANDATORY
                                         ELSE IF_ABAP_BEHV=>FC-F-READ_ONLY )

          %FIELD-OTROOM = COND #( WHEN LS_SURG_MATE-MATERIAL IS NOT INITIAL
*                                       THEN if_abap_behv=>fc-f-mandatory
                                         THEN IF_ABAP_BEHV=>FC-F-READ_ONLY )

          %FIELD-MATERIAL = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
*                                       THEN if_abap_behv=>fc-f-mandatory
                                         THEN IF_ABAP_BEHV=>FC-F-READ_ONLY )

*           %field-Conremarks = COND #( WHEN ls_surg_mate-Otroom IS NOT INITIAL
**                                       THEN if_abap_behv=>fc-f-mandatory
*                                         THEN if_abap_behv=>fc-f-read_only )
           %FIELD-CONREMARKS = COND #( WHEN LS_SURG_MATE-MATERIAL = 'SPECIAL CONSUMABLES'
                                       THEN IF_ABAP_BEHV=>FC-F-MANDATORY
                                       ELSE IF_ABAP_BEHV=>FC-F-READ_ONLY )

           %FIELD-RATE = COND #( WHEN LS_SURG_MATE-OTROOM IS NOT INITIAL
*                                      THEN if_abap_behv=>fc-f-mandatory
                                       THEN IF_ABAP_BEHV=>FC-F-READ_ONLY )

           %ACTION-CANCELOT  = COND #( WHEN LS_SURG_MATE-CANCEL IS INITIAL
                                       AND LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                       AND LS_SURG_MATE-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
                                       THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                       ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

         %DELETE = COND #(  WHEN LS_SURG_MATE-CANCEL IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

         %UPDATE = COND #(  WHEN LS_SURG_MATE-CANCEL IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

                                    ) TO RESULT.

    ENDLOOP.

  ENDMETHOD.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD CANCELOT.

    TYPES: BEGIN OF TY_TOTAL,
             CANCELAMT TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
             CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD,
           END OF TY_TOTAL.

    DATA: LT_TOTAL TYPE TABLE OF TY_TOTAL.

    DATA : CANCEL TYPE ZHIMS_I_IPD_SURG_MATE_I-CANCEL.
    DATA : CANCEL_RSN TYPE ZHIMS_I_IPD_SURG_MATE_I-CANCELRSN.
    DATA : REMARKS TYPE ZHIMS_I_IPD_SURG_MATE_I-REMARKS.

    DATA: LV_NET    TYPE   ZHIMS_I_IPD_SURG_HDR-NETAMT,
          LV_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    DATA: WA_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_HDR ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_HDR).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_MATE_I ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_MATE).

    DATA(LT_KEYS) = KEYS.

    IF LT_KEYS IS NOT INITIAL.
      DATA(LS_KEY) = LT_KEYS[ 1 ].
      CANCEL = 'CANCEL'.
      CANCEL_RSN = LS_KEY-%PARAM-CANCEL_RESON.
      REMARKS    = LS_KEY-%PARAM-REMARKS.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(TIME_ZONE1) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(SYSTIME1).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO TIME DATA(SYSTIME_LOCAL).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO DATE DATA(VALID_DATE).
      TRY.
          DATA(USERNAME)   = CL_ABAP_CONTEXT_INFO=>GET_USER_DESCRIPTION( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE ZHIMS_I_IPD_SURG_MATE_I
         UPDATE FIELDS ( CANCEL CANCELRSN REMARKS CANDT CANCELBY )
         WITH VALUE #( FOR LS_ITEM IN IT_MATE (
                         %KEY      = LS_ITEM-%KEY
                         %IS_DRAFT = LS_ITEM-%IS_DRAFT
                         CANCEL    = CANCEL
                         CANCELRSN = CANCEL_RSN
                         REMARKS   = REMARKS
                         CANDT     = VALID_DATE
                         CANCELBY  = USERNAME
                     %CONTROL = VALUE #(

                    CANCEL    = IF_ABAP_BEHV=>MK-ON
                    CANCELRSN = IF_ABAP_BEHV=>MK-ON
                    REMARKS   = IF_ABAP_BEHV=>MK-ON
                    CANDT     = IF_ABAP_BEHV=>MK-ON
                    CANCELBY  = IF_ABAP_BEHV=>MK-ON

                   ) ) )
                   FAILED DATA(CAN_FAILED)
                   REPORTED DATA(CAN_REPORTED) .

    ENDIF.

    LOOP AT IT_HDR INTO DATA(LS_HDR).
      LOOP AT IT_MATE INTO DATA(LS_MATE).
        IF CANCEL IS NOT INITIAL.
          LV_CANCEL = LS_MATE-RATE.
        ELSE.
          LV_CANCEL = 0.
        ENDIF.
        APPEND VALUE #(
                          CANCELAMT = LV_CANCEL
                          CUKY = 'INR'  )
            TO LT_TOTAL.

        CLEAR: LV_CANCEL.

        LOOP AT LT_TOTAL INTO DATA(LS_TOTAL).
          WA_CANCEL += LS_TOTAL-CANCELAMT.

        ENDLOOP.

        LV_NET = LS_HDR-NETAMT - WA_CANCEL.

      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    UPDATE FIELDS ( NETAMT CANCELAMT )
    WITH VALUE #(  (
                         %KEY         = LS_HDR-%KEY
                         %IS_DRAFT    = LS_HDR-%IS_DRAFT
                         NETAMT       = LV_NET
                         CANCELAMT    = WA_CANCEL

                     %CONTROL = VALUE #(
                    NETAMT      = IF_ABAP_BEHV=>MK-ON
                    CANCELAMT   = IF_ABAP_BEHV=>MK-ON

                    ) ) )

                   FAILED DATA(FAILED_ERROR)
                   REPORTED DATA(REPORTED_ERROR) .

  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_DRUG_I DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_DRUG_I~CAL_AMT.
    METHODS MANDATORY_FIELD_CHECK FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_DRUG_I~MANDATORY_FIELD_CHECK.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_SURG_DRUG_I RESULT RESULT.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_DRUG_I RESULT RESULT.

    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_DRUG_I RESULT RESULT.

    METHODS CANCELDRUG FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_SURG_DRUG_I~CANCELDRUG.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_DRUG_I IMPLEMENTATION.

  METHOD CAL_AMT.

    DATA : IT_SURG TYPE STANDARD TABLE OF ZHIMS_I_IPD_SURG_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID ADMID SYDATE.
    IT_SURG = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID ADMID = ADMID SYDATE = SYDATE ).

    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    EXECUTE CALCULATE_AMOUNT
    FROM VALUE #( ( PATIENTID = KEYS[ 1 ]-PATIENTID ) ( ADMID = KEYS[ 1 ]-ADMID ) ( SYDATE = KEYS[ 1 ]-SYDATE )  ).
*    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD MANDATORY_FIELD_CHECK.

    DATA PERMISSION_REQUEST TYPE STRUCTURE FOR PERMISSIONS REQUEST ZHIMS_I_IPD_SURG_DRUG_I.
    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_DRUG_I.
    DATA(DESCRIPTION_PERMISSION_REQUEST) = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA_REF( REF #( PERMISSION_REQUEST-%FIELD ) ) ).
    DATA(COMPONENTS_PERMISSION_REQUEST) = DESCRIPTION_PERMISSION_REQUEST->GET_COMPONENTS(  ).

    LOOP AT COMPONENTS_PERMISSION_REQUEST INTO DATA(COMPONENT_PERMISSION_REQUEST).
      PERMISSION_REQUEST-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_DRUG_I
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    LOOP AT ENTITIES INTO DATA(ENTITY).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY ZHIMS_I_IPD_SURG_DRUG_I
                FROM VALUE #( ( %KEY = ENTITY-%KEY  ) )
                REQUEST PERMISSION_REQUEST
                RESULT DATA(PERMISSION_RESULT)
                FAILED DATA(FAILED_PERMISSION_RESULT)
                REPORTED DATA(REPORTED_PERMISSION_RESULT).

      LOOP AT COMPONENTS_PERMISSION_REQUEST INTO COMPONENT_PERMISSION_REQUEST.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( PERMISSION_RESULT-INSTANCES[ KEY ENTITY %KEY = ENTITY-%KEY  ]-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY OR
             PERMISSION_RESULT-GLOBAL-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY ) AND
             ENTITY-(COMPONENT_PERMISSION_REQUEST-NAME) IS INITIAL.

          APPEND VALUE #( %TKY = ENTITY-%TKY ) TO FAILED-ZHIMS_I_IPD_SURG_DRUG_I.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR REPORTED_PATIENT.
          REPORTED_PATIENT-%TKY = ENTITY-%TKY.
          REPORTED_PATIENT-%ELEMENT-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
          DATA(ERROR_NAME) = CONV SXCO_AD_OBJECT_NAME(  COMPONENT_PERMISSION_REQUEST-NAME ).
          DATA(ERROR_LABLE) = CONV STRING( '' ).
          TRY.
              ERROR_LABLE = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |{ COMPONENT_PERMISSION_REQUEST-NAME }| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
            CATCH CX_ROOT.
              ERROR_LABLE = ERROR_NAME.
          ENDTRY.
          REPORTED_PATIENT-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                           SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                                           TEXT       = |Mandatory field { ERROR_LABLE } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_IPD_SURG_DRUG_I.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
     ENTITY  ZHIMS_I_IPD_SURG_HDR
     ALL FIELDS WITH CORRESPONDING #( KEYS )
     RESULT DATA(IT_HDR).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_DRUG_I
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(IT_DRUG).

    LOOP AT IT_HDR INTO DATA(WA_HDR).
      LOOP AT IT_DRUG INTO DATA(WA_DRUG).

        SELECT SINGLE * FROM ZIPD_DISCHARGE
         WHERE ZPATIENTID = @WA_DRUG-PATIENTID
         AND ZADMISSIONID = @WA_DRUG-ADMID
         INTO @DATA(LS_DISCHARGE).

        APPEND VALUE #(
          %TKY = WA_DRUG-%TKY

           %ACTION-CANCELDRUG  = COND #( WHEN WA_DRUG-CANCEL IS INITIAL
                                         AND WA_HDR-MEDMOVDOC IS INITIAL
                                         AND LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                         AND WA_DRUG-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
                                         THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                         ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

           %DELETE = COND #(  WHEN WA_DRUG-CANCEL IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                     THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                     ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

           %UPDATE = COND #(  WHEN WA_DRUG-CANCEL IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                     THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                     ELSE IF_ABAP_BEHV=>FC-O-DISABLED )

                    ) TO RESULT.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD CANCELDRUG.

    TYPES: BEGIN OF TY_TOTAL,
             CANCELAMT TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
             CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD,
           END OF TY_TOTAL.
    DATA: LT_TOTAL TYPE TABLE OF TY_TOTAL.

    DATA : CANCEL TYPE ZHIMS_I_IPD_SURG_DRUG_I-CANCEL.
    DATA : CANCEL_RSN TYPE ZHIMS_I_IPD_SURG_DRUG_I-CANCELRSN.
    DATA : REMARKS TYPE ZHIMS_I_IPD_SURG_DRUG_I-REMARKS.

    DATA: LV_NET    TYPE ZHIMS_I_IPD_SURG_HDR-NETAMT,
          LV_DRUG   TYPE ZHIMS_I_IPD_SURG_HDR-DRUGAMT,
          LV_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    DATA: WA_CANCEL TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_HDR ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_HDR).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY  ZHIMS_I_IPD_SURG_DRUG_I ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(IT_DRUG).

    DATA(LT_KEYS) = KEYS.

    IF LT_KEYS IS NOT INITIAL.
      DATA(LS_KEY) = LT_KEYS[ 1 ].
      CANCEL = 'CANCEL'.
      CANCEL_RSN = LS_KEY-%PARAM-CANCEL_RESON.
      REMARKS    = LS_KEY-%PARAM-REMARKS.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(TIME_ZONE1) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(SYSTIME1).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO TIME DATA(SYSTIME_LOCAL).
      CONVERT TIME STAMP SYSTIME1 TIME ZONE TIME_ZONE1 INTO DATE DATA(VALID_DATE).
      TRY.
          DATA(USERNAME)   = CL_ABAP_CONTEXT_INFO=>GET_USER_DESCRIPTION( ).
        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE ZHIMS_I_IPD_SURG_DRUG_I
         UPDATE FIELDS ( CANCEL CANCELRSN REMARKS CANDT CANCELBY )
         WITH VALUE #( FOR LS_DRUG IN IT_DRUG (
                         %KEY      = LS_DRUG-%KEY
                         %IS_DRAFT = LS_DRUG-%IS_DRAFT
                         CANCEL    = CANCEL
                         CANCELRSN = CANCEL_RSN
                         REMARKS   = REMARKS
                         CANDT = VALID_DATE
                         CANCELBY = USERNAME
                     %CONTROL = VALUE #(

                    CANCEL    = IF_ABAP_BEHV=>MK-ON
                    CANCELRSN = IF_ABAP_BEHV=>MK-ON
                    REMARKS   = IF_ABAP_BEHV=>MK-ON
                    CANDT    = IF_ABAP_BEHV=>MK-ON
                    CANCELBY = IF_ABAP_BEHV=>MK-ON

                   ) ) )
                   FAILED DATA(CAN_FAILED)
                   REPORTED DATA(CAN_REPORTED) .

    ENDIF.

    LOOP AT IT_HDR INTO DATA(LS_HDR).
      LOOP AT IT_DRUG INTO DATA(LS_ITEM).
        IF CANCEL IS NOT INITIAL.
          LV_CANCEL = ( LS_ITEM-RATE * LS_ITEM-QUAN ).
        ELSE.
          LV_CANCEL = 0.
        ENDIF.
        APPEND VALUE #(
                          CANCELAMT = LV_CANCEL
                          CUKY = 'INR'  )
            TO LT_TOTAL.

        CLEAR: LV_CANCEL.

        LOOP AT LT_TOTAL INTO DATA(LS_TOTAL).
          WA_CANCEL += LS_TOTAL-CANCELAMT.

        ENDLOOP.

        LV_DRUG = LS_HDR-DRUGAMT - WA_CANCEL.
        LV_NET = LS_HDR-NETAMT - WA_CANCEL.

      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    UPDATE FIELDS ( NETAMT DRUGAMT CANCELAMT )
    WITH VALUE #(  (
                         %KEY         = LS_HDR-%KEY
                         %IS_DRAFT    = LS_HDR-%IS_DRAFT
                         NETAMT       = LV_NET
                         DRUGAMT      = LV_DRUG
                         CANCELAMT    = WA_CANCEL

                     %CONTROL = VALUE #(
                    NETAMT      = IF_ABAP_BEHV=>MK-ON
                    DRUGAMT      = IF_ABAP_BEHV=>MK-ON
                    CANCELAMT   = IF_ABAP_BEHV=>MK-ON

                    ) ) )

                   FAILED DATA(FAILED_ERROR)
                   REPORTED DATA(REPORTED_ERROR) .

  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_HDR DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_HDR RESULT RESULT.

    METHODS SET_VALID_DATE FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~SET_VALID_DATE.
    METHODS CALCULATE_AMOUNT FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_SURG_HDR~CALCULATE_AMOUNT.
    METHODS CAL_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~CAL_AMT.
    METHODS CREATEBILL FOR DETERMINE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~CREATEBILL.
    METHODS MANDATORY_FIELD FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~MANDATORY_FIELD.
    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_SURG_HDR RESULT RESULT.
    METHODS SUBMITINVOICE FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_SURG_HDR~SUBMITINVOICE.
    METHODS STOCKDEDUCT FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~STOCKDEDUCT.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_SURG_HDR RESULT RESULT.

*    METHODS netamount FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_ipd_surg_hdr~netamount.

    METHODS EARLYNUMBERING_CBA_ROLE FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_SURG_HDR\_ROLE.

    METHODS EARLYNUMBERING_CBA_PROC FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_SURG_HDR\_PROC.

    METHODS EARLYNUMBERING_CBA_MATE FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_SURG_HDR\_MATE.

    METHODS EARLYNUMBERING_DRUG FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_SURG_HDR\_DRUG.
    METHODS CREATE_MANDATORY_ROLES FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_SURG_HDR~CREATE_MANDATORY_ROLES.
ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_SURG_HDR IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD EARLYNUMBERING_DRUG.

*    SELECT patientid, itemno FROM zipd_surg_drug_i
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_tab).
*
*    SELECT patientid AS patid, itemno AS item_no FROM zipd_sur_drug_dt
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE patientid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno).
*
*      SELECT MAX( item_no ) FROM @lt_draft AS draftkeys
*       WHERE patid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itemno = lv_itemno.
*        ls_item-Patientid = ls_final_key-Patientid.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-zhims_i_ipd_surg_drug_i.
*
*      ENDLOOP.
*
*    ENDLOOP.

    SELECT PATIENTID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_SUR_DRUG_DT
    FOR ALL ENTRIES IN @ENTITIES
    WHERE PATIENTID = @ENTITIES-PATIENTID
       INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENTID
       INTO @DATA(LV_SLNO1).

      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENTID = LS_FINAL_KEY-PATIENTID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_SURG_DRUG_I.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_MATE.

*    SELECT patientid, itemno FROM zipd_surg_mate_i
*     FOR ALL ENTRIES IN @entities
*     WHERE patientid = @entities-Patientid
*     INTO TABLE @DATA(lt_tab).
*
*    SELECT patientid AS patid, itemno AS item_no FROM zipd_sur_mate_dt
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE patientid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno).
*
*      SELECT MAX( item_no ) FROM @lt_draft AS draftkeys
*       WHERE patid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itemno = lv_itemno.
*        ls_item-Patientid = ls_final_key-Patientid.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-zhims_i_ipd_surg_mate_i.
*
*      ENDLOOP.
*
*
*    ENDLOOP.

    SELECT PATIENTID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_SUR_MATE_DT
       FOR ALL ENTRIES IN @ENTITIES
       WHERE PATIENTID = @ENTITIES-PATIENTID
          INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENTID
       INTO @DATA(LV_SLNO1).

      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENTID = LS_FINAL_KEY-PATIENTID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_SURG_MATE_I.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_PROC.

*    SELECT patientid, itemno FROM zipd_surg_pro_i
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_tab).
*
*    SELECT patientid AS patid, itemno AS item_no FROM zipd_surg_pro_dt
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE patientid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno).
*
*      SELECT MAX( item_no ) FROM @lt_draft AS draftkeys
*       WHERE patid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itemno = lv_itemno.
*        ls_item-Patientid = ls_final_key-Patientid.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-zhims_i_ipd_surg_pro_i.
*
*      ENDLOOP.
*
*    ENDLOOP.

    SELECT PATIENTID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_SURG_PRO_DT
      FOR ALL ENTRIES IN @ENTITIES
      WHERE PATIENTID = @ENTITIES-PATIENTID
         INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENTID
       INTO @DATA(LV_SLNO1).

      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENTID = LS_FINAL_KEY-PATIENTID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_SURG_PRO_I.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_ROLE.


*    SELECT patientid, itemno FROM zipd_surg_role_i
*     FOR ALL ENTRIES IN @entities
*     WHERE patientid = @entities-Patientid
*     INTO TABLE @DATA(lt_tab).
*
*    SELECT patientid AS patid, itemno AS item_no FROM zipd_sur_role_dt
*    FOR ALL ENTRIES IN @entities
*    WHERE patientid = @entities-Patientid
*    INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE patientid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno).
*
*      SELECT MAX( item_no ) FROM @lt_draft AS draftkeys
*       WHERE patid = @ls_final_key-patientid
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itemno = lv_itemno.
*        ls_item-Patientid = ls_final_key-Patientid.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-zhims_i_ipd_surg_role_i.
*
*      ENDLOOP.
*
*    ENDLOOP.

    SELECT PATIENTID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_SUR_ROLE_DT
      FOR ALL ENTRIES IN @ENTITIES
      WHERE PATIENTID = @ENTITIES-PATIENTID
         INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENTID
       INTO @DATA(LV_SLNO1).

      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENTID = LS_FINAL_KEY-PATIENTID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_SURG_ROLE_I.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD SET_VALID_DATE.

    DATA: MAPPED_RESP   TYPE RESPONSE FOR MAPPED ZHIMS_I_IPD_SURG_HDR, "response parameters
          FAILED_RESP   TYPE RESPONSE FOR FAILED ZHIMS_I_IPD_SURG_HDR,
          REPORTED_RESP TYPE RESPONSE FOR REPORTED ZHIMS_I_IPD_SURG_HDR.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.

    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(VALID_TIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO DATE DATA(SYS_DATE).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
 ENTITY ZHIMS_I_IPD_SURG_HDR  ALL FIELDS
 WITH CORRESPONDING #( KEYS )
 RESULT DATA(IPDSURGHD)
 FAILED DATA(IPDSURGHD_READ_FAILED).


    MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
     UPDATE
     FIELDS ( SYDATE SYTIME  ) WITH
       VALUE #(  FOR IPDSURG  IN IPDSURGHD (
                     %KEY     = IPDSURG-%KEY
                     %IS_DRAFT = IPDSURG-%IS_DRAFT
                     PATIENTID = IPDSURG-PATIENTID
*                     sydate = sys_date
                     SYTIME   = VALID_TIME

                  %CONTROL = VALUE #(
*
*                     sydate    = if_abap_behv=>mk-on
                     SYTIME    = IF_ABAP_BEHV=>MK-ON

                    ) ) )
       MAPPED MAPPED_RESP
       FAILED FAILED_RESP
       REPORTED  REPORTED_RESP.

  ENDMETHOD.

*  METHOD netamount.
*
*  DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_surg_hdr, "response parameters
*          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_surg_hdr,
*          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_surg_hdr.
*
*  DATA: lv_surg_fees TYPE p LENGTH 10 DECIMALS 2,
*        lv_drug_amt TYPE p LENGTH 10 DECIMALS 2,
*        lv_total_amt TYPE p LENGTH 10 DECIMALS 2.
*
*    READ ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_final).
*
*    READ ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr BY \_role
*    FIELDS ( Fees CukyField )
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_role).
*
*    LOOP AT it_role INTO DATA(ls_role).
*    IF ls_role-Fees is NOT INITIAL.
*       lv_surg_fees += ls_role-Fees.
*      ELSE.
*        lv_surg_fees = 0.
*       ENDIF.
*
*    ENDLOOP.
*
*    READ ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr BY \_drug
*    FIELDS ( Rate Quan CukyField UnitField )
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_drug).
*
**       MAPPED mapped_resp
**       FAILED failed_resp
**       REPORTED  reported_resp
*
*  ENDMETHOD.

  METHOD CALCULATE_AMOUNT.

    TYPES: BEGIN OF TY_TOTAL,
             SURG      TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
             ANESTH    TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
             ASSIST    TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
             OTHER     TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
             DRUGAMT   TYPE ZHIMS_I_IPD_SURG_HDR-DRUGAMT,
             MATAMT    TYPE ZHIMS_I_IPD_SURG_HDR-DRUGAMT,
             TOTALAMT  TYPE ZHIMS_I_IPD_SURG_HDR-NETAMT,
             CANCELAMT TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
             CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD,
           END OF TY_TOTAL.

    DATA: LT_TOTAL TYPE TABLE OF TY_TOTAL.

    DATA: LV_SURG_FEES TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
          LV_ANESTH    TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
          LV_ASSIST    TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
          LV_OTHER     TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
          LV_DRUG_AMT  TYPE ZHIMS_I_IPD_SURG_HDR-DRUGAMT,
          LV_TOTAL_AMT TYPE ZHIMS_I_IPD_SURG_HDR-NETAMT,
          LV_CANCEL    TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
          LV_CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD.

    DATA: WA_SURG_FEES TYPE ZHIMS_I_IPD_SURG_HDR-SURGEON,
          WA_ANESTH    TYPE ZHIMS_I_IPD_SURG_HDR-ANESTHETIST,
          WA_ASSIST    TYPE ZHIMS_I_IPD_SURG_HDR-ASSISTANT,
          WA_OTHER     TYPE ZHIMS_I_IPD_SURG_HDR-OTHSPC,
          WA_DRUG_AMT  TYPE ZHIMS_I_IPD_SURG_HDR-DRUGAMT,
          WA_CANCEL    TYPE ZHIMS_I_IPD_SURG_HDR-CANCELAMT,
          WA_CUKY      TYPE ZHIMS_I_IPD_SURG_HDR-CUKYFIELD.

    DATA: LV_RATE TYPE P LENGTH 10 DECIMALS 2.
    DATA TEMP_KEYS LIKE KEYS.

    IF KEYS IS NOT INITIAL.
      TEMP_KEYS = VALUE #( ( %CID_REF = KEYS[ 1 ]-%CID_REF %IS_DRAFT = IF_ABAP_BEHV=>MK-ON PATIENTID = KEYS[ 1 ]-PATIENTID
                                ADMID = KEYS[ 2 ]-ADMID SYDATE = KEYS[ 3 ]-SYDATE ) ).
    ENDIF.

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR ALL FIELDS
    WITH CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_FINAL).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_ROLE ALL FIELDS
*    FIELDS ( Rolepl Fees CukyField )
    WITH CORRESPONDING #( IT_FINAL )
    RESULT DATA(IT_ROLE).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_DRUG ALL FIELDS
*    FIELDS ( Rate Quan CukyField UnitField )
    WITH CORRESPONDING #( IT_FINAL )
    RESULT DATA(IT_DRUG).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_MATE ALL FIELDS
*    FIELDS ( Rate Cuky )
    WITH CORRESPONDING #( IT_FINAL )
    RESULT DATA(IT_MATE).

    SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @DATA(IT_VH).
    SORT: IT_VH BY VALUE_POSITION.
*it_vh[ 1 ]-text
    DATA(SURGENT) = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
    DATA(ANTH) = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
    DATA(ASSI) = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
    DATA(OTH) = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
    DATA(PEAD) = TO_UPPER( IT_VH[ 5 ]-TEXT ).
    DATA(CARD) = TO_UPPER( IT_VH[ 6 ]-TEXT ).
    DATA(TRAN) = TO_UPPER( IT_VH[ 7 ]-TEXT ).

*    SELECT * FROM zipd_surg_role_i
*    INTO TABLE @DATA(it_role_item).
*    DELETE it_role_item WHERE Cancel = 'CANCEL'.

    LOOP AT IT_FINAL ASSIGNING FIELD-SYMBOL(<WA_FINAL>).

      LOOP AT IT_ROLE ASSIGNING FIELD-SYMBOL(<WA_ROLE>)
      USING KEY ENTITY
       WHERE PATIENTID = <WA_FINAL>-PATIENTID AND ADMID = <WA_FINAL>-ADMID
       AND CANCEL NE 'CANCEL'.

        IF <WA_ROLE>-CANCEL = 'CANCEL'.
          LV_CANCEL = <WA_ROLE>-FEES.
        ELSE.
          IF <WA_ROLE>-ROLEPL = SURGENT.
            LV_SURG_FEES = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = ANTH.
            LV_ANESTH = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = ASSI.
            LV_ASSIST = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = OTH.
            LV_OTHER = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = PEAD.
            LV_OTHER = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = CARD.
            LV_OTHER = <WA_ROLE>-FEES.
          ELSEIF <WA_ROLE>-ROLEPL = TRAN.
            LV_OTHER = <WA_ROLE>-FEES.
          ENDIF.
        ENDIF.

        APPEND VALUE #(
                   SURG = LV_SURG_FEES
                   ANESTH = LV_ANESTH
                   ASSIST = LV_ASSIST
                   OTHER = LV_OTHER
                   CANCELAMT = LV_CANCEL
                   CUKY = 'INR'
                   ) TO LT_TOTAL.
        CLEAR : LV_SURG_FEES, LV_ANESTH, LV_ASSIST, LV_OTHER, LV_CANCEL.
      ENDLOOP.



      LOOP AT IT_DRUG ASSIGNING FIELD-SYMBOL(<WA_DRUG>)
      USING KEY ENTITY
       WHERE PATIENTID = <WA_FINAL>-PATIENTID AND ADMID = <WA_FINAL>-ADMID
       AND CANCEL NE 'CANCEL'.

*         IF <wa_drug>-Cancel IS INITIAL.
*          IF <wa_drug>-Quan IS NOT INITIAL.
*            lv_drug_amt = ( <wa_drug>-rate * <wa_drug>-quan ).
*          ELSE.
*            lv_drug_amt = 0.
*
*          ENDIF.
*        ENDIF.

        IF <WA_DRUG>-QUAN IS NOT INITIAL.
          IF <WA_DRUG>-CANCEL = 'CANCEL'.
            LV_CANCEL = ( <WA_DRUG>-RATE * <WA_DRUG>-QUAN ).
          ELSE.
            LV_DRUG_AMT = ( <WA_DRUG>-RATE * <WA_DRUG>-QUAN ).

          ENDIF.
        ELSE.
          LV_DRUG_AMT = 0.
        ENDIF.

        APPEND VALUE #(
                      DRUGAMT = LV_DRUG_AMT
                      CANCELAMT = LV_CANCEL
                      CUKY = 'INR'
                      ) TO LT_TOTAL.
        CLEAR: LV_DRUG_AMT, LV_CANCEL.
      ENDLOOP.

      LOOP AT IT_MATE ASSIGNING FIELD-SYMBOL(<WA_MAT>)
      USING KEY ENTITY
       WHERE PATIENTID = <WA_FINAL>-PATIENTID AND ADMID = <WA_FINAL>-ADMID
       AND CANCEL NE 'CANCEL'.

*        IF <wa_mat>-Cancel IS INITIAL.
*          IF <wa_mat>-Rate IS NOT INITIAL.
*            lv_rate = <wa_mat>-Rate.
*          ELSE.
*            lv_rate = 0.
*          ENDIF.
*        ENDIF.

        IF <WA_MAT>-RATE IS NOT INITIAL.
          IF <WA_MAT>-CANCEL = 'CANCEL'.
            LV_CANCEL = <WA_MAT>-RATE.
          ELSE.
            LV_RATE = <WA_MAT>-RATE.
          ENDIF.
        ELSE.
          LV_RATE = 0.
        ENDIF.
        APPEND VALUE #(
                    MATAMT = LV_RATE
                    CANCELAMT = LV_CANCEL
                    CUKY = 'INR'
                    ) TO LT_TOTAL.
        CLEAR: LV_RATE, LV_CANCEL.
      ENDLOOP.

      LOOP AT LT_TOTAL ASSIGNING FIELD-SYMBOL(<LS_TOTAL>).
        WA_SURG_FEES      += <LS_TOTAL>-SURG.
        WA_ANESTH         += <LS_TOTAL>-ANESTH.
        WA_ASSIST         += <LS_TOTAL>-ASSIST.
        WA_OTHER          += <LS_TOTAL>-OTHER.
        WA_DRUG_AMT       += <LS_TOTAL>-DRUGAMT.
        WA_CUKY           =  'INR'.
        LV_TOTAL_AMT       += <LS_TOTAL>-MATAMT.
        WA_CANCEL         += <LS_TOTAL>-CANCELAMT.

      ENDLOOP.
      <WA_FINAL>-SURGEON      =      WA_SURG_FEES .
      <WA_FINAL>-ANESTHETIST  =      WA_ANESTH    .
      <WA_FINAL>-ASSISTANT    =      WA_ASSIST    .
      <WA_FINAL>-OTHSPC       =      WA_OTHER     .
      <WA_FINAL>-DRUGAMT      =      WA_DRUG_AMT  .

      <WA_FINAL>-NETAMT = <WA_FINAL>-SURGEON     +
                          <WA_FINAL>-ANESTHETIST +
                          <WA_FINAL>-ASSISTANT   +
                          <WA_FINAL>-OTHSPC      +
                          <WA_FINAL>-DRUGAMT     +
                          LV_TOTAL_AMT           .

      <WA_FINAL>-CANCELAMT = WA_CANCEL.
      <WA_FINAL>-CUKYFIELD = 'INR'.


      MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_SURG_HDR
      UPDATE FIELDS ( SURGEON ANESTHETIST ASSISTANT OTHSPC DRUGAMT NETAMT CANCELAMT CUKYFIELD )
      WITH CORRESPONDING #( IT_FINAL ).

    ENDLOOP.
    CLEAR : IT_FINAL.
    CLEAR : LT_TOTAL.
  ENDMETHOD.

  METHOD CAL_AMT.

*    DATA : it_surg TYPE STANDARD TABLE OF zhims_i_ipd_surg_hdr WITH UNIQUE SORTED KEY key COMPONENTS Patientid.
*    it_surg = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING Patientid = Patientid ).
*
*    MODIFY ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr
*    EXECUTE calculate_amount
*    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD CREATEBILL.
*    DATA(obj_subbill) = NEW zcl_billhead_api_handler(  ).
*    READ ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr ALL FIELDS WITH
*    CORRESPONDING #( keys )
*    RESULT DATA(lt_surg).
*
*    READ ENTITIES OF zhims_i_ipd_surg_hdr IN LOCAL MODE
*    ENTITY zhims_i_ipd_surg_hdr BY \_mate
*    FIELDS ( Material )
*    WITH CORRESPONDING #( lt_surg )
*    RESULT DATA(lt_mate_item).
*
*    DATA: lv_surg_fees TYPE zhims_i_ipd_surg_hdr-Surgeon,
*          lv_anesth    TYPE zhims_i_ipd_surg_hdr-Anesthetist,
*          lv_assist    TYPE zhims_i_ipd_surg_hdr-Assistant,
*          lv_other     TYPE zhims_i_ipd_surg_hdr-Othspc.
*
*    LOOP AT lt_surg INTO DATA(ls_surg).
**      LOOP AT lt_mate_item INTO DATA(ls_mate_item).
*
*        DATA : ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
*               lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
*               ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
*
*        SELECT SINGLE * FROM zipd_fbill_hdr
*        WHERE patient_id = @ls_surg-Patientid
*        AND adm_id = @ls_surg-Admid
**        AND zdate = @ls_surg-Sydate
*        INTO @DATA(ls_billhdr).
*
**        SELECT SINGLE * FROM zfinalbillhead
**        WHERE matdesc = @ls_mate_item-Material
**        INTO @DATA(ls_surg_billhead).
**
**        SELECT SINGLE * FROM zbill_head_item
**         WHERE  upper( bill_head ) = @ls_surg_billhead-billhead
**         AND upper( bill_subhead ) = @ls_surg_billhead-subbillhead
**         AND patient_id = @ls_billhdr-patient_id
**         AND ipd_bill =   @ls_billhdr-ipd_bill
**         INTO @DATA(ls_bill_head_item).
*
**        ls_bill_head-patient_id = ls_surg-Patientid.
**        ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
**        ls_bill_head-itm_no = ls_bill_head_item-itm_no.
**        ls_bill_head-bill_head = ls_bill_head_item-bill_head.
**        ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead.
*
**      ENDLOOP.
*
*      SELECT SINGLE * FROM zbill_head_item WHERE
*      patient_id  = @ls_billhdr-patient_id
*      AND    ipd_bill =      @ls_billhdr-ipd_bill
*      AND bill_head =     'OPERTAION CHARGES'
*      AND bill_subhead =     'SURGEON FEES'
*      INTO @DATA(ls_billhead_surgn).
*
*      SELECT SINGLE * FROM zbill_head_item WHERE
*      patient_id  = @ls_billhdr-patient_id
*      AND    ipd_bill =      @ls_billhdr-ipd_bill
*      AND bill_head =     'OPERTAION CHARGES'
*      AND bill_subhead =     'ANAESTHESIST FEES'
*      INTO @DATA(ls_billhead_ana).
*
*      SELECT SINGLE * FROM zbill_head_item WHERE
*      patient_id  = @ls_billhdr-patient_id
*      AND    ipd_bill =      @ls_billhdr-ipd_bill
*      AND bill_head =     'OPERTAION CHARGES'
*      AND bill_subhead =     'ASSITANT FEES'
*      INTO @DATA(ls_billhead_assis).
*
*      SELECT SINGLE * FROM zbill_head_item WHERE
*      patient_id  = @ls_billhdr-patient_id
*      AND    ipd_bill =      @ls_billhdr-ipd_bill
*      AND bill_head =     'OPERTAION CHARGES'
*      AND bill_subhead =     'OTHER SPECIALIST FEE'
*      INTO @DATA(ls_billhead_oth).
*      .
*      IF ls_billhead_surgn-bill_subhead is NOT INITIAL.
*
*        ls_bill_head-patient_id = ls_billhead_surgn-patient_id.
*        ls_bill_head-ipd_bill = ls_billhead_surgn-ipd_bill.
*        ls_bill_head-itm_no = ls_billhead_surgn-itm_no.
*        ls_bill_head-bill_head = ls_billhead_surgn-bill_head.
*        ls_bill_head-bill_subhead = ls_billhead_surgn-bill_subhead.
*        ls_bill_head-amount =  ls_surg-Surgeon.
*
*        ls_bill_head-net_amount = ls_bill_head-amount.
*        ls_bill_head-cuky = 'INR'.
*        IF ls_bill_head-bill_head IS NOT INITIAL.
*          TRY.
*              DATA(result) = obj_subbill->billheadupdate( ls_bill_head = ls_bill_head  ).
*            CATCH cx_static_check.
*              "handle exception
*          ENDTRY.
*        ENDIF.
*      ENDIF.
*
*      IF ls_billhead_ana-bill_subhead is NOT INITIAL.
*
*        ls_bill_head-patient_id = ls_billhead_ana-patient_id.
*        ls_bill_head-ipd_bill = ls_billhead_ana-ipd_bill.
*        ls_bill_head-itm_no = ls_billhead_ana-itm_no.
*        ls_bill_head-bill_head = ls_billhead_ana-bill_head.
*        ls_bill_head-bill_subhead = ls_billhead_ana-bill_subhead.
*        ls_bill_head-amount =  ls_surg-Anesthetist.
*
*        ls_bill_head-net_amount = ls_bill_head-amount.
*        ls_bill_head-cuky = 'INR'.
*        IF ls_bill_head-bill_head IS NOT INITIAL.
*          TRY.
*              DATA(result1) = obj_subbill->billheadupdate( ls_bill_head = ls_bill_head  ).
*            CATCH cx_static_check.
*              "handle exception
*          ENDTRY.
*        ENDIF.
*      ENDIF.
*
*      IF ls_billhead_assis-bill_subhead is NOT INITIAL.
*
*        ls_bill_head-patient_id = ls_billhead_assis-patient_id.
*        ls_bill_head-ipd_bill = ls_billhead_assis-ipd_bill.
*        ls_bill_head-itm_no = ls_billhead_assis-itm_no.
*        ls_bill_head-bill_head = ls_billhead_assis-bill_head.
*        ls_bill_head-bill_subhead = ls_billhead_assis-bill_subhead.
*        ls_bill_head-amount = ls_surg-Assistant.
*
*        ls_bill_head-net_amount = ls_bill_head-amount.
*        ls_bill_head-cuky = 'INR'.
*        IF ls_bill_head-bill_head IS NOT INITIAL.
*          TRY.
*              DATA(result2) = obj_subbill->billheadupdate( ls_bill_head = ls_bill_head  ).
*            CATCH cx_static_check.
*              "handle exception
*          ENDTRY.
*        ENDIF.
*      ENDIF.
*
*      IF ls_billhead_oth-bill_subhead is NOT INITIAL.
*
*        ls_bill_head-patient_id = ls_billhead_oth-patient_id.
*        ls_bill_head-ipd_bill = ls_billhead_oth-ipd_bill.
*        ls_bill_head-itm_no = ls_billhead_oth-itm_no.
*        ls_bill_head-bill_head = ls_billhead_oth-bill_head.
*        ls_bill_head-bill_subhead = ls_billhead_oth-bill_subhead.
*        ls_bill_head-amount = ls_surg-Othspc.
*
*        ls_bill_head-net_amount = ls_bill_head-amount.
*        ls_bill_head-cuky = 'INR'.
*        IF ls_bill_head-bill_head IS NOT INITIAL.
*          TRY.
*              DATA(result3) = obj_subbill->billheadupdate( ls_bill_head = ls_bill_head  ).
*            CATCH cx_static_check.
*              "handle exception
*          ENDTRY.
*        ENDIF.
*      ENDIF.
*
*
*    ENDLOOP.

  ENDMETHOD.

  METHOD MANDATORY_FIELD.

    DATA PERMISSION_REQUEST TYPE STRUCTURE FOR PERMISSIONS REQUEST ZHIMS_I_IPD_SURG_HDR.
    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_HDR.
    DATA(DESCRIPTION_PERMISSION_REQUEST) = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA_REF( REF #( PERMISSION_REQUEST-%FIELD ) ) ).
    DATA(COMPONENTS_PERMISSION_REQUEST) = DESCRIPTION_PERMISSION_REQUEST->GET_COMPONENTS(  ).

    LOOP AT COMPONENTS_PERMISSION_REQUEST INTO DATA(COMPONENT_PERMISSION_REQUEST).
      PERMISSION_REQUEST-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    LOOP AT ENTITIES INTO DATA(ENTITY).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY ZHIMS_I_IPD_SURG_HDR
                FROM VALUE #( ( %KEY = ENTITY-%KEY  ) )
                REQUEST PERMISSION_REQUEST
                RESULT DATA(PERMISSION_RESULT)
                FAILED DATA(FAILED_PERMISSION_RESULT)
                REPORTED DATA(REPORTED_PERMISSION_RESULT).

      LOOP AT COMPONENTS_PERMISSION_REQUEST INTO COMPONENT_PERMISSION_REQUEST.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( PERMISSION_RESULT-INSTANCES[ KEY ENTITY %KEY = ENTITY-%KEY  ]-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY OR
             PERMISSION_RESULT-GLOBAL-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY ) AND
             ENTITY-(COMPONENT_PERMISSION_REQUEST-NAME) IS INITIAL.

          APPEND VALUE #( %TKY = ENTITY-%TKY ) TO FAILED-ZHIMS_I_IPD_SURG_HDR.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR REPORTED_PATIENT.
          REPORTED_PATIENT-%TKY = ENTITY-%TKY.
          REPORTED_PATIENT-%ELEMENT-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
          DATA(ERROR_NAME) = CONV SXCO_AD_OBJECT_NAME(  COMPONENT_PERMISSION_REQUEST-NAME ).
          DATA(ERROR_LABLE) = CONV STRING( '' ).
          TRY.
              ERROR_LABLE = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |{ COMPONENT_PERMISSION_REQUEST-NAME }| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
            CATCH CX_ROOT.
              ERROR_LABLE = ERROR_NAME.
          ENDTRY.
          REPORTED_PATIENT-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                           SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                                           TEXT       = |Mandatory field { ERROR_LABLE } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_IPD_SURG_HDR.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDSURGERY'
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF REQUESTED_AUTHORIZATIONS-%CREATE = IF_ABAP_BEHV=>MK-ON.
      IF LS_AUTH-CREATEFLAG = ABAP_TRUE.
        RESULT-%CREATE =  IF_ABAP_BEHV=>AUTH-ALLOWED.
      ELSE.
        RESULT-%CREATE =  IF_ABAP_BEHV=>AUTH-UNAUTHORIZED .
      ENDIF.
    ENDIF.
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
*    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*      IF ls_auth-deleteflag = abap_true.
*        result-%delete =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%delete =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

  METHOD SUBMITINVOICE.

    DATA: LT_DRUG_ITEM_I TYPE STANDARD TABLE OF YMATERIAL_DOCUMENT_SCOM=>TYS_A_MATERIAL_DOCUMENT_ITEM_T WITH NON-UNIQUE DEFAULT KEY.
    DATA(OBJ_STOCK) = NEW ZCL_STOCK_TRANSFER(  ).
    DATA: REPORTED_MED LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_HDR.
    DATA: FAILED_MED LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_HDR.
    DATA: LS_STOCK_DATA     TYPE YMATERIAL_DOCUMENT_SCOM=>TYS_A_MATERIAL_DOCUMENT_HEAD_2.
    DATA: LT_STOCK_ITEM_DATA TYPE STANDARD TABLE OF YMATERIAL_DOCUMENT_SCOM=>TYS_A_MATERIAL_DOCUMENT_ITEM_T WITH NON-UNIQUE DEFAULT KEY.
    DATA: LS_STOCK_ITEM_DATA TYPE YMATERIAL_DOCUMENT_SCOM=>TYS_A_MATERIAL_DOCUMENT_ITEM_T.

    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_HDR)
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_DRUG
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_DRUG_ITEM).

    DATA(LV_UHID) = LT_HDR[ 1 ]-PATIENTID.
    SELECT SINGLE  UPPER( ZLOC_DETL ) FROM ZPATIENT_REG WHERE CUSTOMERID = @LV_UHID
    INTO @DATA(LV_LOCATION)..
    DATA : LS_BP_COMPANY TYPE  ZBP_MASTERDATA.

    SELECT SINGLE * FROM ZBP_MASTERDATA
    WHERE LOCATION = @LV_LOCATION
    AND ROLE = 'CRM000'
    AND DIVISION = 'PH'
    AND DISTCHANNEL EQ 'IP'
    INTO @LS_BP_COMPANY.

    LS_STOCK_DATA-DOCUMENT_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-POSTING_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-GOODS_MOVEMENT_CODE = '03'.
    LS_STOCK_DATA-REFERENCE_DOCUMENT = LS_STOCK_DATA-DOCUMENT_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-POSTING_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-GOODS_MOVEMENT_CODE = '03'.
    LS_STOCK_DATA-REFERENCE_DOCUMENT = LS_STOCK_DATA-DOCUMENT_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-POSTING_DATE = CONV DATN( SYS_DATE ).
    LS_STOCK_DATA-GOODS_MOVEMENT_CODE = '03'.
    LS_STOCK_DATA-REFERENCE_DOCUMENT = LT_HDR[ 1 ]-PATIENTID.

    LOOP AT LT_DRUG_ITEM ASSIGNING FIELD-SYMBOL(<FS_STOCK_ITEM>).
      IF <FS_STOCK_ITEM>-CANCEL IS INITIAL.
        DATA REPORT_ERROR LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_HDR.
        DATA FAILED_ERROR LIKE LINE OF FAILED-ZHIMS_I_IPD_SURG_HDR.
        DATA ERROR_NAME TYPE SXCO_AD_OBJECT_NAME.

        IF LV_LOCATION EQ 'KOLKATA'.
          LS_STOCK_ITEM_DATA-PLANT = 'KL01'.
          LS_STOCK_ITEM_DATA-COST_CENTER = '2012101100'.
        ELSEIF LV_LOCATION EQ 'SILIGURI'.
          LS_STOCK_ITEM_DATA-PLANT = 'SL01'.
          LS_STOCK_ITEM_DATA-COST_CENTER = '3010101100'.
        ENDIF.

        IF <FS_STOCK_ITEM>-STLOCATION IS NOT INITIAL.
          LS_STOCK_ITEM_DATA-STORAGE_LOCATION = <FS_STOCK_ITEM>-STLOCATION.
        ELSEIF LV_LOCATION EQ 'SILIGURI'..
          SELECT SINGLE STORAGELOCATION FROM YVH_IPD_SURG_DRUG_MATE
          WHERE MATERIAL = @<FS_STOCK_ITEM>-MATERIAL
          AND BATCH = @<FS_STOCK_ITEM>-BATCH
          AND PLANT = 'SL01'
          INTO @LS_STOCK_ITEM_DATA-STORAGE_LOCATION.
        ELSEIF LV_LOCATION EQ 'KOLKATA'.
          SELECT SINGLE STORAGELOCATION FROM YVH_IPD_SURG_DRUG_MATE
          WHERE MATERIAL = @<FS_STOCK_ITEM>-MATERIAL
          AND BATCH = @<FS_STOCK_ITEM>-BATCH
          AND PLANT = 'KL01'
          INTO @LS_STOCK_ITEM_DATA-STORAGE_LOCATION.
        ENDIF.
        LS_STOCK_ITEM_DATA-MATERIAL = <FS_STOCK_ITEM>-MATERIAL.
        LS_STOCK_ITEM_DATA-GOODS_MOVEMENT_TYPE = '201'.
        LS_STOCK_ITEM_DATA-QUANTITY_IN_ENTRY_UNIT = <FS_STOCK_ITEM>-QUAN.
        LS_STOCK_ITEM_DATA-BATCH = <FS_STOCK_ITEM>-BATCH.
        LS_STOCK_ITEM_DATA-ENTRY_UNIT = <FS_STOCK_ITEM>-UNITFIELD.
*        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
*        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
*        ls_stock_item_data-issg_or_rcvg_material = '37'.
*        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.


        APPEND LS_STOCK_ITEM_DATA TO LT_DRUG_ITEM_I.
        CLEAR: LS_STOCK_ITEM_DATA.

        SELECT SINGLE * FROM YVH_IPD_SURG_DRUG_MATE
        WHERE MATERIAL = @<FS_STOCK_ITEM>-MATERIAL
        AND BATCH = @<FS_STOCK_ITEM>-BATCH
        AND STORAGELOCATION = @<FS_STOCK_ITEM>-STLOCATION
        INTO @DATA(LS_STOCK).

        IF LS_STOCK IS NOT INITIAL.
          IF LS_STOCK-QTY LT <FS_STOCK_ITEM>-QUAN.
            ERROR_NAME =  'Material'.
            DATA(ERROR) = CONV STRING( '' ).
            TRY.
                ERROR = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |MATERIAL| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
              CATCH CX_ROOT.
                ERROR = ERROR_NAME.
            ENDTRY.
            REPORT_ERROR-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                         SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                                         TEXT       = |{ <FS_STOCK_ITEM>-MATERIAL } stock is deficiat | ).

            APPEND REPORT_ERROR  TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
            CLEAR: REPORT_ERROR.
            APPEND FAILED_ERROR TO FAILED-ZHIMS_I_IPD_SURG_HDR.
            CLEAR: FAILED_ERROR.
          ELSE.

            IF LV_LOCATION EQ 'KOLKATA'.
              LS_STOCK_ITEM_DATA-PLANT = 'KL01'.
              LS_STOCK_ITEM_DATA-COST_CENTER = '2012101100'.
            ELSEIF LV_LOCATION EQ 'SILIGURI'.
              LS_STOCK_ITEM_DATA-PLANT = 'SL01'.
              LS_STOCK_ITEM_DATA-COST_CENTER = '3010101100'.
            ENDIF.

            IF <FS_STOCK_ITEM>-STLOCATION IS NOT INITIAL.
              LS_STOCK_ITEM_DATA-STORAGE_LOCATION = <FS_STOCK_ITEM>-STLOCATION.
            ELSEIF LV_LOCATION EQ 'SILIGURI'..
              SELECT SINGLE STORAGELOCATION FROM YVH_IPD_SURG_DRUG_MATE
              WHERE MATERIAL = @<FS_STOCK_ITEM>-MATERIAL
              AND BATCH = @<FS_STOCK_ITEM>-BATCH
              AND PLANT = 'SL01'
              INTO @LS_STOCK_ITEM_DATA-STORAGE_LOCATION.
            ELSEIF LV_LOCATION EQ 'KOLKATA'.
              SELECT SINGLE STORAGELOCATION FROM YVH_IPD_SURG_DRUG_MATE
              WHERE MATERIAL = @<FS_STOCK_ITEM>-MATERIAL
              AND BATCH = @<FS_STOCK_ITEM>-BATCH
              AND PLANT = 'KL01'
              INTO @LS_STOCK_ITEM_DATA-STORAGE_LOCATION.
            ENDIF.
            LS_STOCK_ITEM_DATA-MATERIAL = <FS_STOCK_ITEM>-MATERIAL.
            LS_STOCK_ITEM_DATA-GOODS_MOVEMENT_TYPE = '201'.
            LS_STOCK_ITEM_DATA-QUANTITY_IN_ENTRY_UNIT = <FS_STOCK_ITEM>-QUAN.
            LS_STOCK_ITEM_DATA-BATCH = <FS_STOCK_ITEM>-BATCH.
            LS_STOCK_ITEM_DATA-ENTRY_UNIT = <FS_STOCK_ITEM>-UNITFIELD.
*        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
*        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
*        ls_stock_item_data-issg_or_rcvg_material = '37'.
*        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.

            APPEND LS_STOCK_ITEM_DATA TO LT_STOCK_ITEM_DATA.
            CLEAR: LS_STOCK_ITEM_DATA.

          ENDIF.
        ELSE.
          ERROR_NAME =  'Material'.
          DATA(ERROR2) = CONV STRING( '' ).
          TRY.
              ERROR2 = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |MATERIAL| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
            CATCH CX_ROOT.
              ERROR2 = ERROR_NAME.
          ENDTRY.
          REPORT_ERROR-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                       SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                                       TEXT       = |Please maintain { <FS_STOCK_ITEM>-MATERIAL } stock | ).

          APPEND REPORT_ERROR  TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
          CLEAR: REPORT_ERROR.
          APPEND FAILED_ERROR TO FAILED-ZHIMS_I_IPD_SURG_HDR.
          CLEAR: FAILED_ERROR.
        ENDIF.

      ENDIF.

    ENDLOOP.

*    MOVE-CORRESPONDING lt_drug_item TO lt_drug_item_i.
    IF LT_DRUG_ITEM_I EQ LT_STOCK_ITEM_DATA .
      TRY.
          DATA LV_ERROR TYPE STRING.
          DATA(LV_RESPONSE_STOCK) = OBJ_STOCK->STOCKTRANSFER(
          EXPORTING
          LS_STOCK_DATA = LS_STOCK_DATA
                            LT_STOCK_ITEM_DATA = LT_STOCK_ITEM_DATA
           IMPORTING
           LV_ERROR = LV_ERROR

           ).
          IF LV_RESPONSE_STOCK-MATERIAL_DOCUMENT IS NOT INITIAL.
            CLEAR : REPORTED_MED.
            REPORTED_MED-%MSG = NEW_MESSAGE_WITH_TEXT(
                               SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-SUCCESS
                               TEXT = |Medicine issued { LV_RESPONSE_STOCK-MATERIAL_DOCUMENT } has been Posted.| ).
            APPEND REPORTED_MED TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
            MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
            ENTITY ZHIMS_I_IPD_SURG_HDR
            UPDATE FIELDS ( MEDMOVDOC )
             WITH
             VALUE #(  FOR LS_HDR  IN LT_HDR (
             %KEY = LS_HDR-%KEY
             %IS_DRAFT = LS_HDR-%IS_DRAFT
             MEDMOVDOC = LV_RESPONSE_STOCK-MATERIAL_DOCUMENT
             %CONTROL-MEDMOVDOC = IF_ABAP_BEHV=>MK-ON ) ).
          ENDIF.
          IF LV_ERROR IS NOT INITIAL.
            CLEAR : REPORTED_MED.
            REPORTED_MED-%MSG = NEW_MESSAGE_WITH_TEXT(
                                 SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                                 TEXT = LV_ERROR ).
            APPEND REPORTED_MED TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
            REPORTED_MED-%MSG = NEW_MESSAGE_WITH_TEXT(
                               SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                               TEXT = |Medicine has not issued.| ).
            APPEND REPORTED_MED TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
*            failed_med-%key = <fs_hdr>-%key.
*              APPEND failed_med-%key TO failed-zhims_i_ipd_surg_hdr.
*              CLEAR: failed_med-%key.
          ENDIF.
        CATCH CX_STATIC_CHECK INTO DATA(LX_STATIC_STOCK).
          "handle exception
      ENDTRY.
    ENDIF.
  ENDMETHOD.

  METHOD STOCKDEDUCT.

    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_IPD_SURG_HDR.
    DATA FAILED_PATIENT LIKE LINE OF FAILED-ZHIMS_I_IPD_SURG_HDR.
    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_DRUG
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_ITEM).

    DATA(ERROR_LABEL) = CONV STRING( '' ).
    DATA ERROR_NAME TYPE SXCO_AD_OBJECT_NAME.
    LOOP AT ENTITIES INTO DATA(ENTITY).
      IF ENTITY-MEDMOVDOC IS INITIAL.

        LOOP AT LT_ITEM INTO DATA(LS_ITEM).
          IF ( LS_ITEM-DRUG IS NOT INITIAL ) AND ( LS_ITEM-CANCEL NE 'CANCEL' ).

*        failed_patient-%key = entity-%key.
            REPORTED_PATIENT-%ACTION-SUBMITINVOICE = IF_ABAP_BEHV=>MK-ON.


            ERROR_LABEL = ERROR_NAME.

            REPORTED_PATIENT-%MSG = NEW_MESSAGE_WITH_TEXT(
                                                         SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-INFORMATION
                                                         TEXT       = |Click Post Button For Stock deduct| ).
            APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_IPD_SURG_HDR.
*        APPEND failed_patient TO failed-zhims_i_ipd_surg_hdr.
*        CLEAR: failed_patient.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.

    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDSURGERY'
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).

    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_SURG_HDR ALL FIELDS WITH
        CORRESPONDING #( KEYS ) RESULT DATA(LT_SURG_HRD).
*    IF lt_surg_hrd IS NOT INITIAL.
*      DATA(ls_hdr) = lt_surg_hrd[ 1 ].
    LOOP AT LT_SURG_HRD INTO DATA(LS_HDR).
      SELECT SINGLE * FROM ZIPD_DISCHARGE
      WHERE ZPATIENTID = @LS_HDR-PATIENTID
      AND ZADMISSIONID = @LS_HDR-ADMID
      INTO @DATA(LS_DISCHARGE).

      SELECT SINGLE * FROM ZIPD_SURG_HDR WHERE
       ADMID = @LS_HDR-ADMID
      AND PATIENTID = @LS_HDR-PATIENTID
      AND SYDATE = @LS_HDR-SYDATE
      INTO @DATA(SURGERYDB).

      APPEND VALUE #(
    %TKY = LS_HDR-%TKY


   %ACTION-EDIT  = COND #( WHEN ( LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                   AND LS_AUTH-UPDATEFLAG = ABAP_TRUE )
                                   OR SURGERYDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %UPDATE = COND #(  WHEN (   LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                   AND LS_AUTH-UPDATEFLAG = ABAP_TRUE )
                                   OR SURGERYDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %DELETE = COND #(  WHEN (   LS_DISCHARGE-ZDISCHARGEID IS INITIAL
                                   AND LS_AUTH-DELETEFLAG = ABAP_TRUE )
                                   OR SURGERYDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %ACTION-SUBMITINVOICE = COND #(  WHEN ( LS_DISCHARGE-ZDISCHARGEID IS INITIAL )
                                   AND ( LS_HDR-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF )
                                   AND LS_HDR-MEDMOVDOC IS INITIAL
                                   AND ( LS_AUTH-READFLAG = ABAP_TRUE )

                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
    ) TO RESULT.
*      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD CREATE_MANDATORY_ROLES.

    "--------------------------------------------
    " Read Header (same as OPD sample)
    "--------------------------------------------
    READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_SURG_HDR
      ALL FIELDS
      WITH CORRESPONDING #( KEYS )
      RESULT DATA(IT_HDR).

    IF IT_HDR IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT IT_HDR INTO DATA(WA_HDR).

      "--------------------------------------------
      " Read existing Role Play items
      "--------------------------------------------
      READ ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_SURG_HDR BY \_ROLE
    ALL FIELDS
    WITH CORRESPONDING #( IT_HDR )
    RESULT DATA(LT_ROLE).

      " If both roles already exist → do nothing
      IF LINE_EXISTS( LT_ROLE[ ROLEPL = 'SURGEON' ] )
      AND LINE_EXISTS( LT_ROLE[ ROLEPL = 'ANAESTHESIST' ] ).
        CONTINUE.
      ENDIF.

      "--------------------------------------------
      " Create mandatory Role Play items
      "--------------------------------------------
      MODIFY ENTITIES OF ZHIMS_I_IPD_SURG_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_SURG_HDR
          CREATE BY \_ROLE
            AUTO FILL CID
            FIELDS ( ROLEPL )
            WITH VALUE #(
              (
                %IS_DRAFT = WA_HDR-%IS_DRAFT
                %KEY      = WA_HDR-%KEY
                %TARGET   = VALUE #(
                  (
                    %IS_DRAFT = WA_HDR-%IS_DRAFT
                    ROLEPL    = 'SURGEON'
                    %CONTROL  = VALUE #(
                      ROLEPL = IF_ABAP_BEHV=>MK-ON
                    )
                  )
                  (
                    %IS_DRAFT = WA_HDR-%IS_DRAFT
                    ROLEPL    = 'ANAESTHESIST'
                    %CONTROL  = VALUE #(
                      ROLEPL = IF_ABAP_BEHV=>MK-ON
                    )
                  )
                )
              )
            )
        REPORTED DATA(LT_REPORTED)
        FAILED   DATA(LT_FAILED)
        MAPPED   DATA(LT_MAPPED).

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
