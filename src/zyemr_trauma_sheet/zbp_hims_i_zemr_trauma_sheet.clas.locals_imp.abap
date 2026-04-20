CLASS lsc_zhims_i_zemr_trauma_sheet DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_zemr_trauma_sheet IMPLEMENTATION.

  METHOD save_modified.

    "*--------------------------------------------------------------------------------
    "* Start Of: Log Generation for Emergency Trauma Sheet | Pritam Chattopadhyay
    "*--------------------------------------------------------------------------------

    "Internal Tables & Working Areas Declaration
    DATA: lt_zemr_trauma_sht TYPE STANDARD TABLE OF zemr_trauma_sht,
          lt_trma_sht_hd_log TYPE STANDARD TABLE OF ztrma_sht_hd_log,
          ls_trma_sht_hd_log TYPE ztrma_sht_hd_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_TRMLOG',
          lv_interval          TYPE c LENGTH 2 VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4 VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.
    lo_get_number = cl_numberrange_buffer=>get_instance( ).

*---------------------- CREATE ------------------------
    IF create-zhims_i_zemr_trauma_sheet IS NOT INITIAL.
      lt_zemr_trauma_sht = CORRESPONDING #( create-zhims_i_zemr_trauma_sheet
                                MAPPING
*                                CLIENT        = CLIENT
                                patientid     = patientid
                                emrno         = emrno
                                admid         = admid
                                zfname        = zfname
                                zmname        = zmname
                                zlname        = zlname
                                "....add all other fields mapped from main table
                                age           = age
                                gender        = gender
                                bedno         = bedno
                                admdoc        = admdoc
                                admdate       = admdate
                                admtime       = admtime
                                priority      = priority
                                methodarriv   = methodarriv
                                "....continue till all required fields
                              ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error).
      ENDTRY.

      DATA: ls_zemr_trauma_sht_create TYPE zemr_trauma_sht.
      LOOP AT lt_zemr_trauma_sht INTO ls_zemr_trauma_sht_create.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_trma_sht_hd_log.
        MOVE-CORRESPONDING ls_zemr_trauma_sht_create TO ls_trma_sht_hd_log.
        ls_trma_sht_hd_log-logid                = lv_number.
        ls_trma_sht_hd_log-zchngby              = sy-uname.
        ls_trma_sht_hd_log-zchangeat            = ztime.
        ls_trma_sht_hd_log-changing_operation   = 'CREATE'.
        APPEND ls_trma_sht_hd_log TO lt_trma_sht_hd_log.
      ENDLOOP.
      IF lt_trma_sht_hd_log IS NOT INITIAL.
        INSERT ztrma_sht_hd_log FROM TABLE @lt_trma_sht_hd_log.
      ENDIF.

    ENDIF.

*---------------------- UPDATE ------------------------
    IF update-zhims_i_zemr_trauma_sheet IS NOT INITIAL.
      lt_zemr_trauma_sht = CORRESPONDING #( update-zhims_i_zemr_trauma_sheet
                                MAPPING
*                                CLIENT        = CLIENT
                                patientid     = patientid
                                emrno         = emrno
                                admid         = admid
                                zfname        = zfname
                                zmname        = zmname
                                zlname        = zlname
                                "....add all other fields mapped from main table
                                age           = age
                                gender        = gender
                                bedno         = bedno
                                admdoc        = admdoc
                                admdate       = admdate
                                admtime       = admtime
                                priority      = priority
                                methodarriv   = methodarriv
                                "....continue till all required fields
                              ).
      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_update).
      ENDTRY.

      DATA: ls_zemr_trauma_sht TYPE zemr_trauma_sht.
      LOOP AT lt_zemr_trauma_sht INTO ls_zemr_trauma_sht.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_trma_sht_hd_log.
        MOVE-CORRESPONDING ls_zemr_trauma_sht TO ls_trma_sht_hd_log.
        ls_trma_sht_hd_log-logid                = lv_number.
        ls_trma_sht_hd_log-zchngby              = sy-uname.
        ls_trma_sht_hd_log-zchangeat            = ztime.
        ls_trma_sht_hd_log-changing_operation   = 'UPDATE'.
        APPEND ls_trma_sht_hd_log TO lt_trma_sht_hd_log.
      ENDLOOP.
      IF lt_trma_sht_hd_log IS NOT INITIAL.
        INSERT ztrma_sht_hd_log FROM TABLE @lt_trma_sht_hd_log.
      ENDIF.

    ENDIF.

*---------------------- DELETE ------------------------
    IF delete-zhims_i_zemr_trauma_sheet IS NOT INITIAL.
      lt_zemr_trauma_sht = CORRESPONDING #( delete-zhims_i_zemr_trauma_sheet
                                MAPPING
*                                CLIENT        = CLIENT
                                patientid     = patientid
                                emrno         = emrno
                                ".... all other fields
                              ).
      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_del).
      ENDTRY.

      DATA: ls_zemr_trauma_sht_del TYPE zemr_trauma_sht.
      LOOP AT lt_zemr_trauma_sht INTO ls_zemr_trauma_sht_del.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_trma_sht_hd_log.
        MOVE-CORRESPONDING ls_zemr_trauma_sht_del TO ls_trma_sht_hd_log.
        ls_trma_sht_hd_log-logid                = lv_number.
        ls_trma_sht_hd_log-zchngby              = sy-uname.
        ls_trma_sht_hd_log-zchangeat            = ztime.
        ls_trma_sht_hd_log-changing_operation   = 'DELETE'.
        APPEND ls_trma_sht_hd_log TO lt_trma_sht_hd_log.
      ENDLOOP.
      IF lt_trma_sht_hd_log IS NOT INITIAL.
        INSERT ZTRMA_SHT_HD_LOG FROM TABLE @LT_TRMA_SHT_HD_LOG.
      ENDIF.

    ENDIF.
    "*--------------------------------------------------------------------------------
    "* End Of: Log Generation for Emergency Trauma Sheet | Pritam Chattopadhyay
    "*--------------------------------------------------------------------------------

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zemr_trauma_sheet DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 20000000,
               c_max TYPE i VALUE 29999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zemr_trauma_sheet RESULT result.
    METHODS print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zemr_trauma_sheet~print.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zemr_trauma_sheet RESULT result.
    METHODS print_truma FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zemr_trauma_sheet~print_truma.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zemr_trauma_sheet RESULT result.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zemr_trauma_sheet~mandatory_field_check.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zemr_trauma_sheet.

    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_zemr_trauma_sheet IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print.

*    TYPES: BEGIN OF TY_XML,
*             EMG_BILL_NO     TYPE ZEMR_NO,
*             PATIENT_NAME    TYPE ZEMR_TRAUMA_SHT-ZFNAME,       "Concat Required
*             AGE             TYPE ZEMR_TRAUMA_SHT-AGE,
*             GENDER          TYPE ZEMR_TRAUMA_SHT-GENDER,
*             ADM_NO          TYPE ZEMR_TRAUMA_SHT-ADMID,
*             PAT_ID          TYPE ZEMR_TRAUMA_SHT-PATIENTID,
*             BED_NO          TYPE ZEMR_TRAUMA_SHT-BEDNO,
*             DT_ADM          TYPE ZEMR_TRAUMA_SHT-ADMDATE,
*             TIME            TYPE ZEMR_TRAUMA_SHT-ADMTIME,
*             ADM_DOC         TYPE ZEMR_TRAUMA_SHT-ADMDOC,
*             PRIORITY        TYPE ZEMR_TRAUMA_SHT-PRIORITY,
*             MLC             TYPE ZEMR_TRAUMA_SHT-MLC,
*             METHOD_ARRIVAL  TYPE ZEMR_TRAUMA_SHT-METHODARRIV,
*             MECH_INJURY     TYPE ZEMR_TRAUMA_SHT-MECHINJURY,
*             ALLEGED_DT      TYPE ZEMR_TRAUMA_SHT-ALLGDATE,
*             ALLEGED_TIME    TYPE ZEMR_TRAUMA_SHT-ALLGTIME,
*             PLACE_INCIDENT  TYPE ZEMR_TRAUMA_SHT-PLCINCIDENT,
*             DETAILS_MECH    TYPE ZEMR_TRAUMA_SHT-DETMECHINJURY,
*             PRE_HOS_TRT     TYPE ZEMR_TRAUMA_SHT-OTHERTREAT,
*             ALLERGIES       TYPE ZEMR_TRAUMA_SHT-ALLERGIES,
*             LMP             TYPE ZEMR_TRAUMA_SHT-LMP,
*             MEDICATION      TYPE ZEMR_TRAUMA_SHT-MEDICATIONS,
*             PAST_MEDI_HIST  TYPE ZEMR_TRAUMA_SHT-PASTMEDHIS,
*             LAST_MEAL       TYPE ZEMR_TRAUMA_SHT-LASTMEAL,
*             LAST_TETANUS    TYPE ZEMR_TRAUMA_SHT-LASTTETANUS,
*             PULS_HR_MIN     TYPE ZEMR_TRAUMA_SHT-PULSE,
*             BLOOD_PRESSURE  TYPE ZEMR_TRAUMA_SHT-ZBP,
*             SAT_RA          TYPE ZEMR_TRAUMA_SHT-O2SATRA,
*             TEMP            TYPE ZEMR_TRAUMA_SHT-ZTEMP,
*             PAIN_SCORE      TYPE ZEMR_TRAUMA_SHT-PAINSCORE,
*             PATENT          TYPE ZEMR_TRAUMA_SHT-AIRPATENT,
*             SPINE_COLL      TYPE ZEMR_TRAUMA_SHT-SPINECOLA,
*             ART_AIR         TYPE ZEMR_TRAUMA_SHT-ARTIAIR,
*             AIR_PRB         TYPE ZEMR_TRAUMA_SHT-AIRPROB,
*             BREATH          TYPE ZEMR_TRAUMA_SHT-BREATHING,
*             CAP_REFILL      TYPE ZEMR_TRAUMA_SHT-CAPREFILL,
*             HEART_SOUND     TYPE ZEMR_TRAUMA_SHT-HEARTSOUND,
*             CARO_R          TYPE ZEMR_TRAUMA_SHT-PLS_R_CARCODIT,
*             CARO_L          TYPE ZEMR_TRAUMA_SHT-PLS_L_CARCODIT,
*             RAD_L           TYPE ZEMR_TRAUMA_SHT-PLS_L_RADIAL,
*             RAD_R           TYPE ZEMR_TRAUMA_SHT-PLS_R_RADIAL,
*             FEMO_L          TYPE ZEMR_TRAUMA_SHT-PLS_L_FEMORAL,
*             FEMO_R          TYPE ZEMR_TRAUMA_SHT-PLS_R_FEMORAL,
*             BRAC_L          TYPE ZEMR_TRAUMA_SHT-PLS_L_BRACIAL,
*             BRAC_R          TYPE ZEMR_TRAUMA_SHT-PLS_R_BRACIAL,
*             FOOT_L          TYPE ZEMR_TRAUMA_SHT-PLS_L_FOOT,
*             FOOT_R          TYPE ZEMR_TRAUMA_SHT-PLS_R_FOOT,
*             CB_GLUC         TYPE ZEMR_TRAUMA_SHT-CBGLUCOSE,
*             ALERT           TYPE ZEMR_TRAUMA_SHT-CONSALERT,
*             VERBAL          TYPE ZEMR_TRAUMA_SHT-CONSVERBAL,
*             PAIN            TYPE ZEMR_TRAUMA_SHT-CONSPAIN,
*             UNRESP          TYPE ZEMR_TRAUMA_SHT-CONSUNRESPONS,
*             EYE_OPN         TYPE ZEMR_TRAUMA_SHT-GEYE,
*             BST_VERB        TYPE ZEMR_TRAUMA_SHT-GBSTVERBAL,
*             BST_MOTOR       TYPE ZEMR_TRAUMA_SHT-GBSTMOTORRSPN,
*             PUP_RIGHT       TYPE ZEMR_TRAUMA_SHT-PLS_R_PUPILS,         "Field not availabe in table
*             PUP_LEFT        TYPE ZEMR_TRAUMA_SHT-PLS_L_PUPILS,         "Field not availabe in table
*             EXPO_EXT_INJ    TYPE ZEMR_TRAUMA_SHT-EXTINJURY,
*             EXPO_LOG_ROLL   TYPE ZEMR_TRAUMA_SHT-LOGROLL,
*             SEC_SURVEY      TYPE ZEMR_TRAUMA_SHT-SECONDERY_SURV,
*             PROV_DIAGON     TYPE ZEMR_TRAUMA_SHT-PROV_DIAGON,
*             CBC             TYPE ZEMR_TRAUMA_SHT-BLD_CBC,
*             UREA            TYPE ZEMR_TRAUMA_SHT-BLD_UREA,
*             CREATINING      TYPE ZEMR_TRAUMA_SHT-BLD_CRETIN,
*             ABG             TYPE ZEMR_TRAUMA_SHT-BLD_ABG,
*             SODIUM          TYPE ZEMR_TRAUMA_SHT-BLD_SOPO,
*             GRP             TYPE ZEMR_TRAUMA_SHT-BLD_GRP,
*             AMYL            TYPE ZEMR_TRAUMA_SHT-BLD_AMY,
*             CLOTTING        TYPE ZEMR_TRAUMA_SHT-BLD_CLOT,
*             CHEST_AP        TYPE ZEMR_TRAUMA_SHT-XRAY_CHESTAP,
*             CSPINE_AP       TYPE ZEMR_TRAUMA_SHT-XRAY_CSPINEAP,
*             PELVIS          TYPE ZEMR_TRAUMA_SHT-XRAY_PELVISAP,
*             OTHER           TYPE ZEMR_TRAUMA_SHT-OTHER_INV,
*             IVCAN           TYPE ZEMR_TRAUMA_SHT-IV_CANNULA,
*             FOLEY           TYPE ZEMR_TRAUMA_SHT-FOLEY_CATHE,
*             CV              TYPE ZEMR_TRAUMA_SHT-CV_LINE,
*             CHEST           TYPE ZEMR_TRAUMA_SHT-CHEST_DRAIN,
*             ET_INT          TYPE ZEMR_TRAUMA_SHT-ET_INTRUBATION,
*             NGTUBE          TYPE ZEMR_TRAUMA_SHT-NG_TUBE,
*             NEEDLE          TYPE ZEMR_TRAUMA_SHT-NEDLE_DECO,
*             PLASTER         TYPE ZEMR_TRAUMA_SHT-PLASTER,
*             THORA           TYPE ZEMR_TRAUMA_SHT-THORACOTOMY,
*             CPR             TYPE ZEMR_TRAUMA_SHT-CPR,
*             TRTMNT_PLAN1    TYPE ZEMR_TRAUMA_SHT-NAME1,
*             TRTMNT_PLAN2    TYPE ZEMR_TRAUMA_SHT-NAME2,
*             TRTMNT_PLAN3    TYPE ZEMR_TRAUMA_SHT-NAME3,
*             TRTMNT_PLAN4    TYPE ZEMR_TRAUMA_SHT-NAME4,
*             TRTMNT_PLAN5    TYPE ZEMR_TRAUMA_SHT-NAME5,
*             TRTMNT_PLAN6    TYPE ZEMR_TRAUMA_SHT-NAME6,
*             ADMIT           TYPE ZEMR_TRAUMA_SHT-DIS1,
*             DISCHRGD        TYPE ZEMR_TRAUMA_SHT-DIS2,
*             ED              TYPE ZEMR_TRAUMA_SHT-DIS3,
*             DIED            TYPE ZEMR_TRAUMA_SHT-DIS4,
*             TR_TM_NAME1     TYPE ZEMR_TRAUMA_SHT-MEMBER1,
*             TR_TM_ARR_TIME1 TYPE ZEMR_TRAUMA_SHT-MEMBER1TIME,
**             TR_TM_ARR_TIME1 TYPE C LENGTH 8,
*             TR_TM_NAME2     TYPE ZEMR_TRAUMA_SHT-MEMBER2,
*             TR_TM_ARR_TIME2 TYPE ZEMR_TRAUMA_SHT-MEMBER2TIME,
**             TR_TM_ARR_TIME2 TYPE C LENGTH 8,
*             TR_TM_NAME3     TYPE ZEMR_TRAUMA_SHT-MEMBER3,
*             TR_TM_ARR_TIME3 TYPE ZEMR_TRAUMA_SHT-MEMBER3TIME,
**             TR_TM_ARR_TIME3 TYPE C LENGTH 8,
**             sign TYPE ZEMR_TRAUMA_SHT-
**             Emg_Phy_Name TYPE ZEMR_TRAUMA_SHT-
**             Dt_tm_trns_dis_lama TYPE ZEMR_TRAUMA_SHT-
**             Date1
**             Time1
**             Mob1
**             Date2
**             Time2
**             Mob2
*
*
*
**             row1       TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
**             row2       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
*           END OF TY_XML.
*
*    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
*          WA_XML TYPE TY_XML.
*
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
*    DATA: RS_FORM TYPE TY_FORM_BODY.
*    DATA: RS_FORM_RCPT TYPE TY_FORM_BODY.
*    DATA: RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
*    DATA: RS_TEMPLATE_RCPT TYPE TY_TEMPLATE_BODY.
*
*    READ ENTITIES OF ZHIMS_I_ZEMR_TRAUMA_SHEET IN LOCAL MODE
*      ENTITY ZHIMS_I_ZEMR_TRAUMA_SHEET  ALL FIELDS WITH
*       CORRESPONDING #( KEYS )
*      RESULT DATA(LT_TRM_EMG_PDF)           "Trauma Emergency
*       FAILED DATA(LT_TRM_EMG_PDF_FAILED).
*
*    LOOP AT LT_TRM_EMG_PDF ASSIGNING FIELD-SYMBOL(<FS_TRM_EMG_PDF>).
*
*      SELECT SINGLE FULL_NAME FROM ZIPD_ADM
*      WHERE ADM_ID EQ @<FS_TRM_EMG_PDF>-ADMID
*      INTO @DATA(LV_FNAME).
*
*      WA_XML-EMG_BILL_NO    = 'DHHI/COP2/F/06A'.
*      WA_XML-PATIENT_NAME   = LV_FNAME.                             "Have to fetch
*      WA_XML-AGE            = <FS_TRM_EMG_PDF>-AGE.
*      WA_XML-GENDER         = <FS_TRM_EMG_PDF>-GENDER.
*      WA_XML-ADM_NO         = <FS_TRM_EMG_PDF>-ADMID.
*      WA_XML-PAT_ID         = <FS_TRM_EMG_PDF>-PATIENTID.
*      WA_XML-BED_NO         = <FS_TRM_EMG_PDF>-BEDNO.
*      WA_XML-DT_ADM         = <FS_TRM_EMG_PDF>-ADMDATE.
*      WA_XML-TIME           = <FS_TRM_EMG_PDF>-ADMTIME.
*      WA_XML-ADM_DOC        = <FS_TRM_EMG_PDF>-ADMDOC.
*      WA_XML-PRIORITY       = <FS_TRM_EMG_PDF>-PRIORITY.
*      WA_XML-MLC            = <FS_TRM_EMG_PDF>-MLC.
*      WA_XML-METHOD_ARRIVAL = <FS_TRM_EMG_PDF>-METHODARRIV.
*      WA_XML-MECH_INJURY    = <FS_TRM_EMG_PDF>-MECHINJURY.
*      WA_XML-ALLEGED_DT     = <FS_TRM_EMG_PDF>-ALLGDATE.
*      WA_XML-ALLEGED_TIME   = <FS_TRM_EMG_PDF>-ALLGTIME.
*      WA_XML-PLACE_INCIDENT = <FS_TRM_EMG_PDF>-PLCINCIDENT.
*      WA_XML-DETAILS_MECH   = <FS_TRM_EMG_PDF>-DETMECHINJURY.
*      WA_XML-PRE_HOS_TRT    = <FS_TRM_EMG_PDF>-OTHERTREAT.
*      WA_XML-ALLERGIES      = <FS_TRM_EMG_PDF>-ALLERGIES.
*      WA_XML-LMP            = <FS_TRM_EMG_PDF>-LMP.
*      WA_XML-MEDICATION     = <FS_TRM_EMG_PDF>-MEDICATIONS.
*      WA_XML-PAST_MEDI_HIST = <FS_TRM_EMG_PDF>-PASTMEDHIS.
*      WA_XML-LAST_MEAL      = <FS_TRM_EMG_PDF>-LASTMEAL.
*      WA_XML-LAST_TETANUS   = <FS_TRM_EMG_PDF>-LASTTETANUS.
*      WA_XML-PULS_HR_MIN    = <FS_TRM_EMG_PDF>-PULSE.
*      WA_XML-BLOOD_PRESSURE = <FS_TRM_EMG_PDF>-ZBP.
*      WA_XML-SAT_RA         = <FS_TRM_EMG_PDF>-O2SATRA.
*      WA_XML-TEMP           = <FS_TRM_EMG_PDF>-ZTEMP.
*      WA_XML-PAIN_SCORE     = <FS_TRM_EMG_PDF>-PAINSCORE.
*      WA_XML-PATENT         = <FS_TRM_EMG_PDF>-AIRPATENT.
*      WA_XML-SPINE_COLL     = <FS_TRM_EMG_PDF>-SPINECOLA.
*      WA_XML-ART_AIR        = <FS_TRM_EMG_PDF>-ARTIAIR.
*      WA_XML-AIR_PRB        = <FS_TRM_EMG_PDF>-AIRPROB.
*      WA_XML-BREATH         = <FS_TRM_EMG_PDF>-BREATHING.
*      WA_XML-CAP_REFILL     = <FS_TRM_EMG_PDF>-CAPREFILL.
*      WA_XML-HEART_SOUND    = <FS_TRM_EMG_PDF>-HEARTSOUND.
*      WA_XML-CARO_R         = <FS_TRM_EMG_PDF>-PLSRCARCODIT.
*      WA_XML-CARO_L         = <FS_TRM_EMG_PDF>-PLSLCARCODIT.
*      WA_XML-RAD_L          = <FS_TRM_EMG_PDF>-PLSLRADIAL.
*      WA_XML-RAD_R          = <FS_TRM_EMG_PDF>-PLSRRADIAL.
*      WA_XML-FEMO_L         = <FS_TRM_EMG_PDF>-PLSLFEMORAL.
*      WA_XML-FEMO_R         = <FS_TRM_EMG_PDF>-PLSRFEMORAL.
*      WA_XML-BRAC_L         = <FS_TRM_EMG_PDF>-PLSLBRACIAL.
*      WA_XML-BRAC_R         = <FS_TRM_EMG_PDF>-PLSRBRACIAL.
*      WA_XML-FOOT_L         = <FS_TRM_EMG_PDF>-PLSLFOOT.
*      WA_XML-FOOT_R         = <FS_TRM_EMG_PDF>-PLSRFOOT.
*      WA_XML-CB_GLUC        = <FS_TRM_EMG_PDF>-CBGLUCOSE.
*      WA_XML-ALERT          = <FS_TRM_EMG_PDF>-CONSALERT.
*      WA_XML-VERBAL         = <FS_TRM_EMG_PDF>-CONSVERBAL.
*      WA_XML-PAIN           = <FS_TRM_EMG_PDF>-CONSPAIN.
*      WA_XML-UNRESP         = <FS_TRM_EMG_PDF>-CONSUNRESPONS.
*      WA_XML-EYE_OPN        = <FS_TRM_EMG_PDF>-GEYE.
*      WA_XML-BST_VERB       = <FS_TRM_EMG_PDF>-GBSTVERBAL.
*      WA_XML-BST_MOTOR      = <FS_TRM_EMG_PDF>-GBSTMOTORRSPN.
*      WA_XML-PUP_RIGHT     = <FS_TRM_EMG_PDF>-PLSRPUPILS.
*      WA_XML-PUP_LEFT      = <FS_TRM_EMG_PDF>-PLSLPUPILS.
*      WA_XML-EXPO_EXT_INJ   = <FS_TRM_EMG_PDF>-EXTINJURY.
*      WA_XML-EXPO_LOG_ROLL  = <FS_TRM_EMG_PDF>-LOGROLL.
*      WA_XML-SEC_SURVEY     = <FS_TRM_EMG_PDF>-SECONDERYSURV.
*      WA_XML-PROV_DIAGON    = <FS_TRM_EMG_PDF>-PROVDIAGON.
*      WA_XML-CBC            = <FS_TRM_EMG_PDF>-BLDCBC.
*      WA_XML-UREA           = <FS_TRM_EMG_PDF>-BLDUREA.
*      WA_XML-CREATINING     = <FS_TRM_EMG_PDF>-BLDCRETIN.
*      WA_XML-ABG            = <FS_TRM_EMG_PDF>-BLDABG.
*      WA_XML-SODIUM         = <FS_TRM_EMG_PDF>-BLDSOPO.
*      WA_XML-GRP            = <FS_TRM_EMG_PDF>-BLDGRP.
*      WA_XML-AMYL           = <FS_TRM_EMG_PDF>-BLDAMY.
*      WA_XML-CLOTTING       = <FS_TRM_EMG_PDF>-BLDCLOT.
*      WA_XML-CHEST_AP       = <FS_TRM_EMG_PDF>-XRAYCHESTAP.
*      WA_XML-CSPINE_AP      = <FS_TRM_EMG_PDF>-XRAYCSPINEAP.
*      WA_XML-PELVIS         = <FS_TRM_EMG_PDF>-XRAYPELVISAP.
*      WA_XML-OTHER          = <FS_TRM_EMG_PDF>-OTHERINV.
*      WA_XML-IVCAN          = <FS_TRM_EMG_PDF>-IVCANNULA.
*      WA_XML-FOLEY          = <FS_TRM_EMG_PDF>-FOLEYCATHE.
*      WA_XML-CV             = <FS_TRM_EMG_PDF>-CVLINE.
*      WA_XML-CHEST          = <FS_TRM_EMG_PDF>-CHESTDRAIN.
*      WA_XML-ET_INT         = <FS_TRM_EMG_PDF>-ETINTRUBATION.
*      WA_XML-NGTUBE         = <FS_TRM_EMG_PDF>-NGTUBE.
*      WA_XML-NEEDLE         = <FS_TRM_EMG_PDF>-NEDLEDECO.
*      WA_XML-PLASTER        = <FS_TRM_EMG_PDF>-PLASTER.
*      WA_XML-THORA          = <FS_TRM_EMG_PDF>-THORACOTOMY.
*      WA_XML-CPR            = <FS_TRM_EMG_PDF>-CPR.
*      WA_XML-TRTMNT_PLAN1   = <FS_TRM_EMG_PDF>-NAME1.
*      WA_XML-TRTMNT_PLAN2   = <FS_TRM_EMG_PDF>-NAME2.
*      WA_XML-TRTMNT_PLAN3   = <FS_TRM_EMG_PDF>-NAME3.
*      WA_XML-TRTMNT_PLAN4   = <FS_TRM_EMG_PDF>-NAME4.
*      WA_XML-TRTMNT_PLAN5   = <FS_TRM_EMG_PDF>-NAME5.
*      WA_XML-TRTMNT_PLAN6   = <FS_TRM_EMG_PDF>-NAME6.
*      WA_XML-ADMIT          = <FS_TRM_EMG_PDF>-DIS1.
*      WA_XML-DISCHRGD       = <FS_TRM_EMG_PDF>-DIS2.
*      WA_XML-ED             = <FS_TRM_EMG_PDF>-DIS3.
*      WA_XML-DIED           = <FS_TRM_EMG_PDF>-DIS4.
*
*      WA_XML-TR_TM_NAME1    = <FS_TRM_EMG_PDF>-MEMBER1.
*      IF <FS_TRM_EMG_PDF>-MEMBER1TIME IS NOT INITIAL.
*        WA_XML-TR_TM_ARR_TIME1 = <FS_TRM_EMG_PDF>-MEMBER1TIME.
*
**      ELSE.
**        CLEAR WA_XML-TR_TM_ARR_TIME1.
**        WA_XML-TR_TM_ARR_TIME1 = ' '.
*      ENDIF.
*
*      WA_XML-TR_TM_NAME2     = <FS_TRM_EMG_PDF>-MEMBER2.
*      IF <FS_TRM_EMG_PDF>-MEMBER2TIME GT 0.
*        WA_XML-TR_TM_ARR_TIME2 = <FS_TRM_EMG_PDF>-MEMBER2TIME.
*      ENDIF.
*
*      WA_XML-TR_TM_NAME3     = <FS_TRM_EMG_PDF>-MEMBER3.
*      IF <FS_TRM_EMG_PDF>-MEMBER3TIME GT '0'.
*        WA_XML-TR_TM_ARR_TIME3 = <FS_TRM_EMG_PDF>-MEMBER3TIME.
*      ENDIF.
*
*      CLEAR LV_FNAME.
*
*    ENDLOOP.
*
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
*                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
*                                  ).
*
*    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.
*
*    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
*
*    CALL TRANSFORMATION ZYEMR_TRAUMA_SHEET SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'token_type' VALUE = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
*        DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).
*
*
*        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
*        DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).
*
*        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
*                              ).
*        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES_IPD>).
*          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_IPD>-NAME I_PATH = <FS_COOKIES_IPD>-PATH I_VALUE = <FS_COOKIES_IPD>-VALUE
*                                                         I_DOMAIN = <FS_COOKIES_IPD>-DOMAIN I_EXPIRES = <FS_COOKIES_IPD>-EXPIRES I_SECURE = <FS_COOKIES_IPD>-SECURE ).
*        ENDLOOP.
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        "set request method and execute request
*        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
*        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
*        DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).
*
*    LOOP AT ITAB INTO DATA(LS_TAB).
*
*      IF SY-TABIX EQ 1.
*        SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(W_LEN) = STRLEN( LS_TAB ).
*        W_LEN = W_LEN - 1.
**        subtract 1 from W_LEN.
*        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_TRAUMA' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR.
*            "handle exception
*        ENDTRY.
*        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).
*
*
*        DATA LR_DATA TYPE REF TO DATA.
*        LR_DATA = /UI2/CL_JSON=>GENERATE(
*          JSON = LV_RESPONSE2
*          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*        ).
*        IF LR_DATA IS BOUND.
*          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
*          __JSON2ABAP(
*            EXPORTING
*              IR_INPUT_DATA = <DATA>
*            CHANGING
*              CR_ABAP_DATA = RS_FORM
*          ).
*
*        ENDIF.
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_TRAUMA/templates/ZYEMR_TRAUMA' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .
*
*        "adding headers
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
*            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZEMG_NRML_TREAT/ZEMG_NRML_TREAT"}' ).
*          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
*
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).
*
*        ENDTRY.
*        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*
*    DATA LR_DATA2 TYPE REF TO DATA.
*    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
*  JSON = LV_RESPONSE3
*  PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*    IF LR_DATA2 IS BOUND.
*      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2_OPD>).
*      __JSON2ABAP(
*          EXPORTING
*            IR_INPUT_DATA = <DATA2_OPD>
*          CHANGING
*            CR_ABAP_DATA = RS_TEMPLATE
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).
*    TRY.
*        CL_FP_ADS_UTIL=>render_pdf(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
**            IV_PQ_NAME      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            ev_pdf          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.
*
*    <FS_TRM_EMG_PDF>-ATTACHMENT = LV_PDF.
*    <FS_TRM_EMG_PDF>-MIMETYPE = 'APPLICATION/PDF'.
*
*    CONCATENATE <FS_TRM_EMG_PDF>-ADMID '.PDF' INTO <FS_TRM_EMG_PDF>-FILENAME.
*
*    MODIFY ENTITIES OF ZHIMS_I_ZEMR_TRAUMA_SHEET IN LOCAL MODE
*    ENTITY ZHIMS_I_ZEMR_TRAUMA_SHEET
*    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
*    WITH CORRESPONDING #( LT_TRM_EMG_PDF )
*    REPORTED DATA(REPORT_PDF)
*    FAILED DATA(FAILED_PDF).

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ETS'               "Emergency Trauma Sheet
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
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

  METHOD print_truma.

    TYPES: BEGIN OF ty_xml,
             emg_bill_no     TYPE zemr_no,
             patient_name    TYPE zpatient_name,       "Concat Required
             age             TYPE c LENGTH 40,
             gender          TYPE zemr_trauma_sht-gender,
             adm_no          TYPE zemr_trauma_sht-admid,
             pat_id          TYPE zemr_trauma_sht-patientid,
             bed_no          TYPE zemr_trauma_sht-bedno,
             dt_adm          TYPE zemr_trauma_sht-admdate,
             time            TYPE zemr_trauma_sht-admtime,
             adm_doc         TYPE zemr_trauma_sht-admdoc,
             priority        TYPE zemr_trauma_sht-priority,
             mlc             TYPE zemr_trauma_sht-mlc,
             method_arrival  TYPE zemr_trauma_sht-methodarriv,
             mech_injury     TYPE zemr_trauma_sht-mechinjury,
             alleged_dt      TYPE zemr_trauma_sht-allgdate,
             alleged_time    TYPE zemr_trauma_sht-allgtime,
             place_incident  TYPE zemr_trauma_sht-plcincident,
             details_mech    TYPE zemr_trauma_sht-detmechinjury,
             pre_hos_trt     TYPE zemr_trauma_sht-othertreat,
             allergies       TYPE zemr_trauma_sht-allergies,
             lmp             TYPE zemr_trauma_sht-lmp,
             medication      TYPE zemr_trauma_sht-medications,
             past_medi_hist  TYPE zemr_trauma_sht-pastmedhis,
             last_meal       TYPE zemr_trauma_sht-lastmeal,
             last_tetanus    TYPE zemr_trauma_sht-lasttetanus,
             puls_hr_min     TYPE zemr_trauma_sht-pulse,
             blood_pressure  TYPE zemr_trauma_sht-zbp,
             sat_ra          TYPE zemr_trauma_sht-o2satra,
             temp            TYPE zemr_trauma_sht-ztemp,
             pain_score      TYPE zemr_trauma_sht-painscore,
             patent          TYPE zemr_trauma_sht-airpatent,
             spine_coll      TYPE zemr_trauma_sht-spinecola,
             art_air         TYPE zemr_trauma_sht-artiair,
             air_prb         TYPE zemr_trauma_sht-airprob,
             breath          TYPE zemr_trauma_sht-breathing,
             cap_refill      TYPE zemr_trauma_sht-caprefill,
             heart_sound     TYPE zemr_trauma_sht-heartsound,
             caro_r          TYPE zemr_trauma_sht-pls_r_carcodit,
             caro_l          TYPE zemr_trauma_sht-pls_l_carcodit,
             rad_l           TYPE zemr_trauma_sht-pls_l_radial,
             rad_r           TYPE zemr_trauma_sht-pls_r_radial,
             femo_l          TYPE zemr_trauma_sht-pls_l_femoral,
             femo_r          TYPE zemr_trauma_sht-pls_r_femoral,
             brac_l          TYPE zemr_trauma_sht-pls_l_bracial,
             brac_r          TYPE zemr_trauma_sht-pls_r_bracial,
             foot_l          TYPE zemr_trauma_sht-pls_l_foot,
             foot_r          TYPE zemr_trauma_sht-pls_r_foot,
             cb_gluc         TYPE zemr_trauma_sht-cbglucose,
             alert           TYPE zemr_trauma_sht-consalert,
             verbal          TYPE zemr_trauma_sht-consverbal,
             pain            TYPE zemr_trauma_sht-conspain,
             unresp          TYPE zemr_trauma_sht-consunrespons,
             eye_opn         TYPE zemr_trauma_sht-geye,
             bst_verb        TYPE zemr_trauma_sht-gbstverbal,
             bst_motor       TYPE zemr_trauma_sht-gbstmotorrspn,
             pup_right       TYPE zemr_trauma_sht-pls_r_pupils,         "Field not availabe in table
             pup_left        TYPE zemr_trauma_sht-pls_l_pupils,         "Field not availabe in table
             expo_ext_inj    TYPE zemr_trauma_sht-extinjury,
             expo_log_roll   TYPE zemr_trauma_sht-logroll,
             sec_survey      TYPE zemr_trauma_sht-secondery_surv,
             prov_diagon     TYPE zemr_trauma_sht-prov_diagon,
             cbc             TYPE zemr_trauma_sht-bld_cbc,
             urea            TYPE zemr_trauma_sht-bld_urea,
             creatining      TYPE zemr_trauma_sht-bld_cretin,
             abg             TYPE zemr_trauma_sht-bld_abg,
             sodium          TYPE zemr_trauma_sht-bld_sopo,
             grp             TYPE zemr_trauma_sht-bld_grp,
             amyl            TYPE zemr_trauma_sht-bld_amy,
             clotting        TYPE zemr_trauma_sht-bld_clot,
             chest_ap        TYPE zemr_trauma_sht-xray_chestap,
             cspine_ap       TYPE zemr_trauma_sht-xray_cspineap,
             pelvis          TYPE zemr_trauma_sht-xray_pelvisap,
             other           TYPE zemr_trauma_sht-other_inv,
             ivcan           TYPE zemr_trauma_sht-iv_cannula,
             foley           TYPE zemr_trauma_sht-foley_cathe,
             cv              TYPE zemr_trauma_sht-cv_line,
             chest           TYPE zemr_trauma_sht-chest_drain,
             et_int          TYPE zemr_trauma_sht-et_intrubation,
             ngtube          TYPE zemr_trauma_sht-ng_tube,
             needle          TYPE zemr_trauma_sht-nedle_deco,
             plaster         TYPE zemr_trauma_sht-plaster,
             thora           TYPE zemr_trauma_sht-thoracotomy,
             cpr             TYPE zemr_trauma_sht-cpr,
             trtmnt_plan1    TYPE zemr_trauma_sht-name1,
             trtmnt_plan2    TYPE zemr_trauma_sht-name2,
             trtmnt_plan3    TYPE zemr_trauma_sht-name3,
             trtmnt_plan4    TYPE zemr_trauma_sht-name4,
             trtmnt_plan5    TYPE zemr_trauma_sht-name5,
             trtmnt_plan6    TYPE zemr_trauma_sht-name6,
             admit           TYPE zemr_trauma_sht-dis1,
             dischrgd        TYPE zemr_trauma_sht-dis2,
             ed              TYPE zemr_trauma_sht-dis3,
             died            TYPE zemr_trauma_sht-dis4,
             tr_tm_name1     TYPE zemr_trauma_sht-member1,
             tr_tm_arr_time1 TYPE zemr_trauma_sht-member1time,
*             TR_TM_ARR_TIME1 TYPE C LENGTH 8,
             tr_tm_name2     TYPE zemr_trauma_sht-member2,
             tr_tm_arr_time2 TYPE zemr_trauma_sht-member2time,
*             TR_TM_ARR_TIME2 TYPE C LENGTH 8,
             tr_tm_name3     TYPE zemr_trauma_sht-member3,
             tr_tm_arr_time3 TYPE zemr_trauma_sht-member3time,
*             TR_TM_ARR_TIME3 TYPE C LENGTH 8,
*             sign TYPE ZEMR_TRAUMA_SHT-
             emg_phy_name    TYPE c LENGTH 80,
*             Dt_tm_trns_dis_lama TYPE ZEMR_TRAUMA_SHT-
*             Date1
*             Time1
*             Mob1
*             Date2
*             Time2
*             Mob2
*             row1       TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
*             row2       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).

    READ ENTITIES OF zhims_i_zemr_trauma_sheet IN LOCAL MODE
      ENTITY zhims_i_zemr_trauma_sheet  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_trm_emg_pdf)           "Trauma Emergency
       FAILED DATA(lt_trm_emg_pdf_failed).

    LOOP AT lt_trm_emg_pdf ASSIGNING FIELD-SYMBOL(<fs_trm_emg_pdf>).

      SELECT SINGLE zdob, zage
      FROM zpatient_reg
      WHERE customerid EQ @<fs_trm_emg_pdf>-patientid
      INTO ( @DATA(lv_dob), @<fs_trm_emg_pdf>-age ).

*      DATA(obj_class) = NEW zdate_to_age(  ).
**      lv_cdate = sys_date.
*      obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
*      e_year = e_years.
*      e_month = e_months.
*      e_day = e_days.

      SELECT SINGLE * FROM zpatient_reg
       WHERE customerid EQ @<fs_trm_emg_pdf>-patientid
       INTO  @DATA(wa_pat_reg).

      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF wa_pat_reg-zdob IS INITIAL.
        SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE wa_pat_reg-zage wa_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.
      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
          CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

        ENDIF.
      ENDIF.

      SELECT SINGLE supplier FROM i_supplier
        WHERE upper( suppliername ) EQ @<fs_trm_emg_pdf>-admdoc INTO @DATA(lv_doc_id).

*      SELECT SINGLE full_name FROM zipd_adm
*      WHERE adm_id EQ @<fs_trm_emg_pdf>-admid
*      INTO @DATA(lv_fname).

      wa_xml-emg_bill_no    = 'DHHI/COP2/F/06A'.
      CONCATENATE wa_pat_reg-ztitle wa_pat_reg-zfname wa_pat_reg-zmname wa_pat_reg-zlname INTO wa_xml-patient_name SEPARATED BY space.
*      wa_xml-patient_name   = <fs_trm_emg_pdf>-Zfname.                             "Have to fetch
*      wa_xml-age            = <fs_trm_emg_pdf>-age.
*      CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-age SEPARATED BY space.
      wa_xml-gender         = <fs_trm_emg_pdf>-gender.
      wa_xml-adm_no         = <fs_trm_emg_pdf>-emrno.
      wa_xml-pat_id         = <fs_trm_emg_pdf>-patientid.
      wa_xml-bed_no         = <fs_trm_emg_pdf>-bedno.
      wa_xml-dt_adm         = <fs_trm_emg_pdf>-admdate.
      wa_xml-time           = <fs_trm_emg_pdf>-admtime.
      wa_xml-adm_doc        = <fs_trm_emg_pdf>-admdoc.
      wa_xml-priority       = <fs_trm_emg_pdf>-priority.
      wa_xml-mlc            = <fs_trm_emg_pdf>-mlc.
      wa_xml-method_arrival = <fs_trm_emg_pdf>-methodarriv.
      wa_xml-mech_injury    = <fs_trm_emg_pdf>-mechinjury.
      wa_xml-alleged_dt     = <fs_trm_emg_pdf>-allgdate.
      wa_xml-alleged_time   = <fs_trm_emg_pdf>-allgtime.
      wa_xml-place_incident = <fs_trm_emg_pdf>-plcincident.
      wa_xml-details_mech   = <fs_trm_emg_pdf>-detmechinjury.
      wa_xml-pre_hos_trt    = <fs_trm_emg_pdf>-othertreat.
      wa_xml-allergies      = <fs_trm_emg_pdf>-allergies.
      wa_xml-lmp            = <fs_trm_emg_pdf>-lmp.
      wa_xml-medication     = <fs_trm_emg_pdf>-medications.
      wa_xml-past_medi_hist = <fs_trm_emg_pdf>-pastmedhis.
      wa_xml-last_meal      = <fs_trm_emg_pdf>-lastmeal.
      wa_xml-last_tetanus   = <fs_trm_emg_pdf>-lasttetanus.
      wa_xml-puls_hr_min    = <fs_trm_emg_pdf>-pulse.
      wa_xml-blood_pressure = <fs_trm_emg_pdf>-zbp.
      wa_xml-sat_ra         = <fs_trm_emg_pdf>-o2satra.
      wa_xml-temp           = <fs_trm_emg_pdf>-ztemp.
      wa_xml-pain_score     = <fs_trm_emg_pdf>-painscore.

      IF <fs_trm_emg_pdf>-airpatent = abap_true.
*      wa_xml-patent         = <fs_trm_emg_pdf>-airpatent.
        wa_xml-patent         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-spinecola = abap_true.
*      wa_xml-spine_coll     = <fs_trm_emg_pdf>-spinecola.
        wa_xml-spine_coll     = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-artiair = abap_true.
*      wa_xml-art_air        = <fs_trm_emg_pdf>-artiair.
        wa_xml-art_air        = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-airprob = abap_true.
*      wa_xml-air_prb        = <fs_trm_emg_pdf>-airprob.
        wa_xml-air_prb        = 'Y'.
      ENDIF.
      wa_xml-breath         = <fs_trm_emg_pdf>-breathing.
      wa_xml-cap_refill     = <fs_trm_emg_pdf>-caprefill.
      wa_xml-heart_sound    = <fs_trm_emg_pdf>-heartsound.
      wa_xml-caro_r         = <fs_trm_emg_pdf>-plsrcarcodit.
      wa_xml-caro_l         = <fs_trm_emg_pdf>-plslcarcodit.
      wa_xml-rad_l          = <fs_trm_emg_pdf>-plslradial.
      wa_xml-rad_r          = <fs_trm_emg_pdf>-plsrradial.
      wa_xml-femo_l         = <fs_trm_emg_pdf>-plslfemoral.
      wa_xml-femo_r         = <fs_trm_emg_pdf>-plsrfemoral.
      wa_xml-brac_l         = <fs_trm_emg_pdf>-plslbracial.
      wa_xml-brac_r         = <fs_trm_emg_pdf>-plsrbracial.
      wa_xml-foot_l         = <fs_trm_emg_pdf>-plslfoot.
      wa_xml-foot_r         = <fs_trm_emg_pdf>-plsrfoot.
      wa_xml-cb_gluc        = <fs_trm_emg_pdf>-cbglucose.

      IF <fs_trm_emg_pdf>-consalert =  abap_true.
*      wa_xml-alert          = <fs_trm_emg_pdf>-consalert.
        wa_xml-alert          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-consverbal = abap_true.
*      wa_xml-verbal         = <fs_trm_emg_pdf>-consverbal.
        wa_xml-verbal         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-conspain = abap_true.
*      wa_xml-pain           = <fs_trm_emg_pdf>-conspain.
        wa_xml-pain           = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-consunrespons = abap_true.
*      wa_xml-unresp         = <fs_trm_emg_pdf>-consunrespons.
        wa_xml-unresp         = 'Y'.
      ENDIF.
      wa_xml-eye_opn        = <fs_trm_emg_pdf>-geye.
      wa_xml-bst_verb       = <fs_trm_emg_pdf>-gbstverbal.
      wa_xml-bst_motor      = <fs_trm_emg_pdf>-gbstmotorrspn.
      wa_xml-pup_right     = <fs_trm_emg_pdf>-plsrpupils.
      wa_xml-pup_left      = <fs_trm_emg_pdf>-plslpupils.
      wa_xml-expo_ext_inj   = <fs_trm_emg_pdf>-extinjury.
      wa_xml-expo_log_roll  = <fs_trm_emg_pdf>-logroll.
      wa_xml-sec_survey     = <fs_trm_emg_pdf>-seconderysurv.
      wa_xml-prov_diagon    = <fs_trm_emg_pdf>-provdiagon.

      IF <fs_trm_emg_pdf>-bldcbc = abap_true.
*      wa_xml-cbc            = <fs_trm_emg_pdf>-bldcbc.
        wa_xml-cbc            = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldurea = abap_true.
*      wa_xml-urea           = <fs_trm_emg_pdf>-bldurea.
        wa_xml-urea           = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldcretin = abap_true.
*      wa_xml-creatining     = <fs_trm_emg_pdf>-bldcretin.
        wa_xml-creatining     = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldabg = abap_true.
*      wa_xml-abg            = <fs_trm_emg_pdf>-bldabg.
        wa_xml-abg            = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldsopo = abap_true.
*      wa_xml-sodium         = <fs_trm_emg_pdf>-bldsopo.
        wa_xml-sodium         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldgrp = abap_true.
*      wa_xml-grp            = <fs_trm_emg_pdf>-bldgrp.
        wa_xml-grp            = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldamy = abap_true.
*      wa_xml-amyl           = <fs_trm_emg_pdf>-bldamy.
        wa_xml-amyl           = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-bldclot = abap_true.
*      wa_xml-clotting       = <fs_trm_emg_pdf>-bldclot.
        wa_xml-clotting       = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-xraychestap = abap_true.
*      wa_xml-chest_ap       = <fs_trm_emg_pdf>-xraychestap.
        wa_xml-chest_ap       = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-xraycspineap = abap_true.
*      wa_xml-cspine_ap      = <fs_trm_emg_pdf>-xraycspineap.
        wa_xml-cspine_ap      = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-xraypelvisap = abap_true.
*      wa_xml-pelvis         = <fs_trm_emg_pdf>-xraypelvisap.
        wa_xml-pelvis         = 'Y'.
      ENDIF.
      wa_xml-other          = <fs_trm_emg_pdf>-otherinv.
      IF <fs_trm_emg_pdf>-ivcannula = abap_true.
*      wa_xml-ivcan          = <fs_trm_emg_pdf>-ivcannula.
        wa_xml-ivcan          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-foleycathe = abap_true.
*      wa_xml-foley          = <fs_trm_emg_pdf>-foleycathe.
        wa_xml-foley          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-cvline =  abap_true.
*      wa_xml-cv             = <fs_trm_emg_pdf>-cvline.
        wa_xml-cv             = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-chestdrain = abap_true.
        wa_xml-chest          = <fs_trm_emg_pdf>-chestdrain.
        wa_xml-chest          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-etintrubation = abap_true.
*      wa_xml-et_int         = <fs_trm_emg_pdf>-etintrubation.
        wa_xml-et_int         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-ngtube = abap_true.
        wa_xml-ngtube         = <fs_trm_emg_pdf>-ngtube.
        wa_xml-ngtube         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-nedledeco = abap_true.
*      wa_xml-needle         = <fs_trm_emg_pdf>-nedledeco.
        wa_xml-needle         = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-plaster = abap_true.
*      wa_xml-plaster        = <fs_trm_emg_pdf>-plaster.
        wa_xml-plaster        = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-thoracotomy = abap_true.
*      wa_xml-thora          = <fs_trm_emg_pdf>-thoracotomy.
        wa_xml-thora          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-cpr = abap_true.
*      wa_xml-cpr            = <fs_trm_emg_pdf>-cpr.
        wa_xml-cpr            = 'Y'.
      ENDIF.
      wa_xml-trtmnt_plan1   = <fs_trm_emg_pdf>-name1.
      wa_xml-trtmnt_plan2   = <fs_trm_emg_pdf>-name2.
      wa_xml-trtmnt_plan3   = <fs_trm_emg_pdf>-name3.
      wa_xml-trtmnt_plan4   = <fs_trm_emg_pdf>-name4.
      wa_xml-trtmnt_plan5   = <fs_trm_emg_pdf>-name5.
      wa_xml-trtmnt_plan6   = <fs_trm_emg_pdf>-name6.

      IF <fs_trm_emg_pdf>-dis1 = abap_true.
*      wa_xml-admit          = <fs_trm_emg_pdf>-dis1.
        wa_xml-admit          = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-dis2 = abap_true.
*      wa_xml-dischrgd       = <fs_trm_emg_pdf>-dis2.
        wa_xml-dischrgd       = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-dis3 = abap_true.
*      wa_xml-ed             = <fs_trm_emg_pdf>-dis3.
        wa_xml-ed             = 'Y'.
      ENDIF.
      IF <fs_trm_emg_pdf>-dis4 = abap_true.
*      wa_xml-died           = <fs_trm_emg_pdf>-dis4.
        wa_xml-died           = 'Y'.
      ENDIF.
*      wa_xml-emg_phy_name   = <fs_trm_emg_pdf>-Admdoc.
      CONCATENATE <fs_trm_emg_pdf>-admdoc '(' lv_doc_id ')' INTO wa_xml-emg_phy_name SEPARATED BY space.

      wa_xml-tr_tm_name1    = <fs_trm_emg_pdf>-member1.
      IF <fs_trm_emg_pdf>-member1time IS NOT INITIAL.
        wa_xml-tr_tm_arr_time1 = <fs_trm_emg_pdf>-member1time.

*      ELSE.
*        CLEAR WA_XML-TR_TM_ARR_TIME1.
*        WA_XML-TR_TM_ARR_TIME1 = ' '.
      ENDIF.

      wa_xml-tr_tm_name2     = <fs_trm_emg_pdf>-member2.
      IF <fs_trm_emg_pdf>-member2time GT 0.
        wa_xml-tr_tm_arr_time2 = <fs_trm_emg_pdf>-member2time.
      ENDIF.

      wa_xml-tr_tm_name3     = <fs_trm_emg_pdf>-member3.
      IF <fs_trm_emg_pdf>-member3time GT '0'.
        wa_xml-tr_tm_arr_time3 = <fs_trm_emg_pdf>-member3time.
      ENDIF.


*      CLEAR lv_fname.

    ENDLOOP.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyemr_trauma_sheet SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_TRAUMA' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_TRAUMA/templates/ZYEMR_TRAUMA' ).

        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZEMG_NRML_TREAT/ZEMG_NRML_TREAT"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

    <fs_trm_emg_pdf>-attachment = lv_pdf.
    <fs_trm_emg_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_trm_emg_pdf>-patientid '.PDF' INTO <fs_trm_emg_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_zemr_trauma_sheet IN LOCAL MODE
    ENTITY zhims_i_zemr_trauma_sheet
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_trm_emg_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zemr_trauma_sht FIELDS MAX( emrno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zemr_trauma_dt FIELDS MAX( emrno ) INTO @DATA(id_max1).
    LOOP AT entities INTO DATA(entity).

      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF entity-%is_draft = if_abap_behv=>mk-on.
          IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
            id_max = id_max1.
            id_max += 1.
          ELSE.
            id_max += 1.
          ENDIF.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.
*
      entity-emrno = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zemr_trauma_sheet.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_zemr_trauma_sheet IN LOCAL MODE
          ENTITY zhims_i_zemr_trauma_sheet ALL FIELDS
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_emr).
    LOOP AT lt_emr INTO DATA(ls_emr).

      TRY.
          DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      SELECT SINGLE * FROM zauth_admin_tab
      WHERE appname = 'ETS'               "Emergency Trauma Sheet
      AND userid = @lv_user_bp
      INTO @DATA(ls_auth).

      SELECT SINGLE * FROM zemr_trauma_sht WHERE
              patientid = @ls_emr-patientid
              AND emrno = @ls_emr-emrno
              INTO @DATA(emrdb).

      APPEND VALUE #(

     %tky = ls_emr-%tky
   %action-edit  = COND #( WHEN  ls_auth-updateflag = abap_true
                                   OR emrdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR emrdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR emrdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )



     %action-print_truma  = COND #( WHEN ls_emr-%is_draft = if_abap_behv=>mk-off
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )
               ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zemr_trauma_sheet.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zemr_trauma_sheet.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_zemr_trauma_sheet IN LOCAL MODE
    ENTITY zhims_i_zemr_trauma_sheet
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zemr_trauma_sheet
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zemr_trauma_sheet.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_zemr_trauma_sheet.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
