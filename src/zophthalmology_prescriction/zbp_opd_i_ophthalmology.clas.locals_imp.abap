CLASS lhc_zopd_i_ophthalmology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_ophthalmology RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_ophthalmology RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_ophthalmology~setpredefined_data.
    METHODS ophthal FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_ophthalmology~ophthal RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zopd_i_ophthalmology RESULT result.
    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_ophthalmology~fetchdata.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_ophthalmology\_med.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zopd_i_ophthalmology IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
  ENTITY zopd_i_ophthalmology
  ALL  FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_ophthalmology).

    LOOP AT lt_ophthalmology ASSIGNING FIELD-SYMBOL(<fs_ophthalmology>).
      APPEND VALUE #( %tky = <fs_ophthalmology>-%tky
*
*              %field-painscore = COND #( WHEN <fs_ophthalmology>-painscreening = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-elos = COND #( WHEN <fs_ophthalmology>-hospitalization = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-patientname = COND #( WHEN <fs_ophthalmology>-patientname IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-patientid = COND #( WHEN <fs_ophthalmology>-patientid IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-gender = COND #( WHEN <fs_ophthalmology>-gender IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-zage = COND #( WHEN <fs_ophthalmology>-zage IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-zage_unit = COND #( WHEN <fs_ophthalmology>-zage_unit IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-payername = COND #( WHEN <fs_ophthalmology>-payername IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*             %field-zdate = COND #( WHEN <fs_ophthalmology>-zdate IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-doctorname = COND #( WHEN <fs_ophthalmology>-doctorname IS NOT INITIAL
*                                   THEN if_abap_behv=>fc-f-read_only
*                                   ELSE if_abap_behv=>fc-f-read_only )

       ) TO result.

    ENDLOOP.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPHTHAL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
    ENTITY zopd_i_ophthalmology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-ophthal  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.


  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
       ENTITY zopd_i_ophthalmology ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_neuro).
    LOOP AT it_neuro INTO DATA(wa_neuro).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_neuro-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_neuro-opdbill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
      ENTITY zopd_i_ophthalmology
      UPDATE FIELDS ( patientname gender patientid zdate doctorname zage zage_unit payername
      zphy_hr zphy_bp zphy_rr zphy_temp  zphy_ht zphy_wt  )
      WITH VALUE #( ( %key = wa_neuro-%key
                      %is_draft = wa_neuro-%is_draft
                       patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      zdate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
*                               = ls_pat_detl-doctorid
                      zage              = ls_pat_detl-age
                      zage_unit         = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      zphy_hr          =  ls_nur_detl-bodypres
                      zphy_bp           =  ls_nur_detl-resprate
                      zphy_ht            =  ls_nur_detl-height
                      zphy_wt            =  ls_nur_detl-weight
                      zphy_rr           = ls_nur_detl-pulse
                      zphy_temp        =  ls_nur_detl-bodytemp
*                      phy_rhythm       =  ls_nur_detl-resprate
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      zdate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
*                      doctorid         = if_abap_behv=>mk-on
                      zage              = if_abap_behv=>mk-on
                      zage_unit          = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      zphy_hr           = if_abap_behv=>mk-on
                      zphy_bp            = if_abap_behv=>mk-on
                      zphy_ht             = if_abap_behv=>mk-on
                      zphy_wt             = if_abap_behv=>mk-on
                      zphy_rr            = if_abap_behv=>mk-on

                      zphy_temp        = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.


  ENDMETHOD.

  METHOD ophthal.

**********************************************************************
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

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
**********************************************************************

    TYPES: BEGIN OF zappa,
             appa_y TYPE string,
             appa_n TYPE string,
           END OF zappa.

    TYPES: BEGIN OF zorient,
             ori_y TYPE string,
             ori_n TYPE string,
           END OF zorient.

    TYPES: BEGIN OF iji,
             iji_y TYPE string,
             iji_n TYPE string,
           END OF iji.

    TYPES: BEGIN OF zcni,
             cn_y TYPE string,
             cn_n TYPE string,
           END OF zcni.

    TYPES: BEGIN OF znsd,
             nsd_y TYPE string,
             nsd_n TYPE string,
           END OF znsd.

    TYPES: BEGIN OF zdtris,
             dtr_y TYPE string,
             dtr_n TYPE string,
           END OF zdtris.

    TYPES: BEGIN OF zmoti,
             mor_n TYPE string,
             mor_a TYPE string,
             mol_n TYPE string,
             mol_a TYPE string,
           END OF zmoti.

    TYPES: BEGIN OF zcover,
             covr_n TYPE string,
             covr_a TYPE string,
             covl_n TYPE string,
             covl_a TYPE string,
           END OF zcover.

    TYPES: BEGIN OF zconf,
             confr_n TYPE string,
             confr_a TYPE string,
             confl_n TYPE string,
             confl_a TYPE string,
           END OF zconf.

    TYPES: BEGIN OF zlids,
             lidsr_n TYPE string,
             lidsr_a TYPE string,
             lidsl_n TYPE string,
             lidsl_a TYPE string,
           END OF zlids.

    TYPES: BEGIN OF zlg,
             lgr_n TYPE string,
             lgr_a TYPE string,
             lgl_n TYPE string,
             lgl_a TYPE string,
           END OF zlg.

    TYPES: BEGIN OF zlds,
             lsdr_n TYPE string,
             lsdr_a TYPE string,
             lsdl_n TYPE string,
             lsdl_a TYPE string,
           END OF zlds.

    TYPES: BEGIN OF zorbit,
             orr_n TYPE string,
             orr_a TYPE string,
             orl_n TYPE string,
             orl_a TYPE string,
           END OF zorbit.

    TYPES: BEGIN OF zpln,
             plnr_n TYPE string,
             plnr_a TYPE string,
             plnl_n TYPE string,
             plnl_a TYPE string,
           END OF zpln.

    TYPES: BEGIN OF zconj,
             conjr_n TYPE string,
             conjr_a TYPE string,
             conjl_n TYPE string,
             conjl_a TYPE string,
           END OF zconj.

    TYPES: BEGIN OF zcorn,
             cornr_n TYPE string,
             cornr_a TYPE string,
             cornl_n TYPE string,
             cornl_a TYPE string,
           END OF zcorn.

    TYPES: BEGIN OF zante,
             anter_n TYPE string,
             anter_a TYPE string,
             antel_n TYPE string,
             antel_a TYPE string,
           END OF zante.

    TYPES: BEGIN OF zexam,
             examr_n TYPE string,
             examr_a TYPE string,
             examl_n TYPE string,
             examl_a TYPE string,
           END OF zexam.

    TYPES: BEGIN OF zpup,
             pur_n TYPE string,
             pur_a TYPE string,
             pul_n TYPE string,
             pul_a TYPE string,
           END OF zpup.

    TYPES : BEGIN OF zlens,
              lensr_n TYPE string,
              lensr_a TYPE string,
              lensl_n TYPE string,
              lensl_a TYPE string,
            END OF zlens.

    TYPES: BEGIN OF zsize1,
             sizr_n TYPE string,
             sizr_a TYPE string,
             sizl_n TYPE string,
             sizl_a TYPE string,
           END OF zsize1.

    TYPES: BEGIN OF zappearance1,
             appar_n TYPE string,
             appar_a TYPE string,
             appal_n TYPE string,
             appal_a TYPE string,
           END OF zappearance1.

    TYPES: BEGIN OF znfl,
             nflr_n TYPE string,
             nflr_a TYPE string,
             nfll_n TYPE string,
             nfll_a TYPE string,
           END OF znfl.

    TYPES: BEGIN OF zcdr,
             cd_re TYPE string,
             cd_le TYPE string,
           END OF zcdr.

    TYPES: BEGIN OF zoptic_other_comm,
             optic_other_comm TYPE string,
           END OF zoptic_other_comm.

    TYPES: BEGIN OF zvessels,
             vesr_n TYPE string,
             vesr_a TYPE string,
             vesl_n TYPE string,
             vesl_a TYPE string,
           END OF zvessels.

    TYPES: BEGIN OF zmacu,
             masr_n TYPE string,
             masr_a TYPE string,
             masl_n TYPE string,
             masl_a TYPE string,
           END OF zmacu.

    TYPES: BEGIN OF zperi,
             perr_n TYPE string,
             perr_a TYPE string,
             perl_n TYPE string,
             perl_a TYPE string,
           END OF zperi.
    TYPES: BEGIN OF zretina_other_com,
             retina_other_comm TYPE string,
           END OF zretina_other_com.
    TYPES: BEGIN OF ty_psych_abnrmfnd,
             psych_abnrmfnd TYPE string,
           END OF ty_psych_abnrmfnd.

    TYPES: BEGIN OF ty_neuro_abnrmfnd,
             neuro_abnrmfnd TYPE string,
           END OF ty_neuro_abnrmfnd.

    TYPES: BEGIN OF ty_moti_abnrmfnd,
             moti_abnrmfnd TYPE string,
           END OF ty_moti_abnrmfnd.

    TYPES: BEGIN OF ty_cover_abnrmfnd,
             cover_abnrmfnd TYPE string,
           END OF ty_cover_abnrmfnd.

    TYPES: BEGIN OF ty_conf_abnrmfnd,
             conf_abnrmfnd TYPE string,
           END OF ty_conf_abnrmfnd.

    TYPES: BEGIN OF ty_adn_abnrmfnd,
             adn_abnrmfnd TYPE string,
           END OF ty_adn_abnrmfnd.

    TYPES: BEGIN OF ty_conj_abnrmfnd,
             conj_abnrmfnd TYPE string,
           END OF ty_conj_abnrmfnd.

    TYPES: BEGIN OF ty_corn_abnrmfnd,
             corn_abnrmfnd TYPE string,
           END OF ty_corn_abnrmfnd.

    TYPES: BEGIN OF ty_ante_abnrmfnd,
             ante_abnrmfnd TYPE string,
           END OF ty_ante_abnrmfnd.

    TYPES: BEGIN OF ty_exam_abnrmfnd,
             exam_abnrmfnd TYPE string,
           END OF ty_exam_abnrmfnd.

    TYPES: BEGIN OF ty_optic_abnrmfnd,
             optic_abnrmfnd TYPE string,
           END OF ty_optic_abnrmfnd.

    TYPES: BEGIN OF ty_retina_abnrmfnd,
             retina_abnrmfnd TYPE string,
           END OF ty_retina_abnrmfnd.

    TYPES: BEGIN OF ty_lens_abnrmfnd,
             lens_abnrmfnd TYPE string,
           END OF ty_lens_abnrmfnd.


    TYPES: BEGIN OF ty_medicine,
             medicine_name TYPE c LENGTH 255,
             route         TYPE c LENGTH 15,
             dosage        TYPE c LENGTH 20,
             value         TYPE c LENGTH 3,
             duration      TYPE c LENGTH 10,
             when          TYPE c LENGTH 20,
           END OF ty_medicine.

    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.

    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.

    DATA: it_medicine TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine TYPE ty_medicine.

    TYPES: BEGIN OF zclinical_data,
             opd_bill          TYPE string,
             patname           TYPE string,
             doc_name          TYPE string,
             bill_date         TYPE string,
             pat_age           TYPE string,
             uhid              TYPE string,
             gender            TYPE string,
             vist_date         TYPE string,
             payername         TYPE string,
             chief_comp        TYPE string,
             allergy           TYPE string,
             his_prest_illness TYPE string,
             nopain            TYPE string,
             pain              TYPE string,
             pain_score        TYPE string,
             pmd_no            TYPE string,
             pmd_yes           TYPE string,
             dia_yes           TYPE string,
             dia_no            TYPE string,
             hyper_yes         TYPE string,
             hyper_no          TYPE string,
             cad_yes           TYPE string,
             cad_no            TYPE string,
             surg_yes          TYPE string,
             surg_no           TYPE string,
             fami_dia_yes      TYPE string,
             fami_dia_no       TYPE string,
             fami_hyper_yes    TYPE string,
             fami_hyper_no     TYPE string,
             fami_cad_yes      TYPE string,
             fami_cad_no       TYPE string,
             fami_surg_yes     TYPE string,
             fami_surg_no      TYPE string,
             social_hist       TYPE string,
             current_medi      TYPE string,
             sitting_blood     TYPE string,
             pulse_rate        TYPE string,
             respiration       TYPE string,
             spo2              TYPE string,
             temperature       TYPE string,
             height            TYPE string,
             weight            TYPE string,
             nutri_yes         TYPE string,
             nutri_no          TYPE string,
             appearance        TYPE string,
             past_others       TYPE string,
             fami_others       TYPE string,
             appa              TYPE STANDARD TABLE OF zappa WITH NON-UNIQUE DEFAULT KEY,
             orient            TYPE STANDARD TABLE OF zorient WITH NON-UNIQUE DEFAULT KEY,
             iji               TYPE STANDARD TABLE OF iji WITH NON-UNIQUE DEFAULT KEY,
             cni               TYPE STANDARD TABLE OF zcni WITH NON-UNIQUE DEFAULT KEY,
             nsd               TYPE STANDARD TABLE OF znsd WITH NON-UNIQUE DEFAULT KEY,
             dtris             TYPE STANDARD TABLE OF zdtris WITH NON-UNIQUE DEFAULT KEY,
             moti              TYPE STANDARD TABLE OF zmoti WITH NON-UNIQUE DEFAULT KEY,
             cover             TYPE STANDARD TABLE OF zcover WITH NON-UNIQUE DEFAULT KEY,
             conf              TYPE STANDARD TABLE OF zconf WITH NON-UNIQUE DEFAULT KEY,
             lids              TYPE STANDARD TABLE OF zlids WITH NON-UNIQUE DEFAULT KEY,
             lg                TYPE STANDARD TABLE OF zlg WITH NON-UNIQUE DEFAULT KEY,
             lds               TYPE STANDARD TABLE OF zlds WITH NON-UNIQUE DEFAULT KEY,
             orbit             TYPE STANDARD TABLE OF zorbit WITH NON-UNIQUE DEFAULT KEY,
             pln               TYPE STANDARD TABLE OF zpln WITH NON-UNIQUE DEFAULT KEY,
             conj              TYPE STANDARD TABLE OF zconj WITH NON-UNIQUE DEFAULT KEY,
             corn              TYPE STANDARD TABLE OF zcorn WITH NON-UNIQUE DEFAULT KEY,
             ante              TYPE STANDARD TABLE OF zante WITH NON-UNIQUE DEFAULT KEY,
             exam              TYPE STANDARD TABLE OF zexam WITH NON-UNIQUE DEFAULT KEY,
             pup               TYPE STANDARD TABLE OF zpup WITH NON-UNIQUE DEFAULT KEY,
             lens              TYPE STANDARD TABLE OF zlens WITH NON-UNIQUE DEFAULT KEY,
             size1             TYPE STANDARD TABLE OF zsize1 WITH NON-UNIQUE DEFAULT KEY,
             appearance1       TYPE STANDARD TABLE OF zappearance1 WITH NON-UNIQUE DEFAULT KEY,
             nfl               TYPE STANDARD TABLE OF znfl WITH NON-UNIQUE DEFAULT KEY,
             cdr               TYPE STANDARD TABLE OF zcdr WITH NON-UNIQUE DEFAULT KEY,
             optic_other_com   TYPE STANDARD TABLE OF zoptic_other_comm WITH NON-UNIQUE DEFAULT KEY,
             vessels           TYPE STANDARD TABLE OF zvessels WITH NON-UNIQUE DEFAULT KEY,
             macu              TYPE STANDARD TABLE OF zmacu WITH NON-UNIQUE DEFAULT KEY,
             peri              TYPE STANDARD TABLE OF zperi WITH NON-UNIQUE DEFAULT KEY,
             retina_other_com  TYPE STANDARD TABLE OF zretina_other_com WITH NON-UNIQUE DEFAULT KEY,
             psych_abnrmfnd    TYPE STANDARD TABLE OF ty_psych_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             neuro_abnrmfnd    TYPE STANDARD TABLE OF ty_neuro_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             moti_abnrmfnd     TYPE STANDARD TABLE OF ty_moti_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             cover_abnrmfnd    TYPE STANDARD TABLE OF ty_cover_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             conf_abnrmfnd     TYPE STANDARD TABLE OF ty_conf_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             adn_abnrmfnd      TYPE STANDARD TABLE OF ty_adn_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             conj_abnrmfnd     TYPE STANDARD TABLE OF ty_conj_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             corn_abnrmfnd     TYPE STANDARD TABLE OF ty_corn_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             ante_abnrmfnd     TYPE STANDARD TABLE OF ty_ante_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             exam_abnrmfnd     TYPE STANDARD TABLE OF ty_exam_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             optic_abnrmfnd    TYPE STANDARD TABLE OF ty_optic_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             retina_abnrmfnd   TYPE STANDARD TABLE OF ty_retina_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             lens_abnrmfnd     TYPE STANDARD TABLE OF ty_lens_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             neuro_other_comm  TYPE string,
             uncorr_re         TYPE string,
             uncorr_le         TYPE string,
             acceptance        TYPE string,
             corr_re           TYPE string,
             corr_le           TYPE string,
             corn_re_abnrmfnd  TYPE string,
             corn_le_abnrmfnd  TYPE string,
*             lens_abnrmfnd     TYPE string,
             examr_abnrmfnd    TYPE string,
             examl_abnrmfnd    TYPE string,
             intra_pre_re      TYPE string,
             intra_pre_le      TYPE string,
             dilated           TYPE string,
             undilated         TYPE string,
             pdfd              TYPE string,
             inv_plan          TYPE string,
             medi_adv          TYPE string,
             hr_yes            TYPE string,
             hr_no             TYPE string,
             elos              TYPE string,
             curr_date         TYPE string,
             curr_time         TYPE string,
             signature         TYPE zattach,
             remarks           TYPE string,
             if_other          TYPE string,
             flw_date          TYPE string,
             medicine          TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             doctor_name       TYPE c LENGTH 120,
             degree            TYPE c LENGTH 120,
             registration      TYPE c LENGTH 120,
             follow_date       TYPE zdate,
             investigation     TYPE c LENGTH 1000,
           END OF zclinical_data.

    DATA: wa_final TYPE zclinical_data.

    DATA: it_appa             TYPE STANDARD TABLE OF zappa,
          wa_appa             TYPE zappa,
          it_orient           TYPE STANDARD TABLE OF zorient,
          wa_orient           TYPE zorient,
          it_iji              TYPE STANDARD TABLE OF iji,
          wa_iji              TYPE iji,
          it_cni              TYPE STANDARD TABLE OF zcni,
          wa_cni              TYPE zcni,
          it_nsd              TYPE STANDARD TABLE OF znsd,
          wa_nsd              TYPE znsd,
          it_dtris            TYPE STANDARD TABLE OF zdtris,
          wa_dtris            TYPE zdtris,
          it_moti             TYPE STANDARD TABLE OF zmoti,
          wa_moti             TYPE zmoti,
          it_cover            TYPE STANDARD TABLE OF zcover,
          wa_cover            TYPE zcover,
          it_conf             TYPE STANDARD TABLE OF zconf,
          wa_conf             TYPE zconf,
          it_lids             TYPE STANDARD TABLE OF zlids,
          wa_lids             TYPE zlids,
          it_lg               TYPE STANDARD TABLE OF zlg,
          wa_lg               TYPE zlg,
          it_lds              TYPE STANDARD TABLE OF zlds,
          wa_lds              TYPE zlds,
          it_orbit            TYPE STANDARD TABLE OF zorbit,
          wa_orbit            TYPE zorbit,
          it_pln              TYPE STANDARD TABLE OF zpln,
          wa_pln              TYPE zpln,
          it_conj             TYPE STANDARD TABLE OF zconj,
          wa_conj             TYPE zconj,
          it_corn             TYPE STANDARD TABLE OF zcorn,
          wa_corn             TYPE zcorn,
          it_ante             TYPE STANDARD TABLE OF zante,
          wa_ante             TYPE zante,
          it_exam             TYPE STANDARD TABLE OF zexam,
          wa_exam             TYPE zexam,
          it_pup              TYPE STANDARD TABLE OF zpup,
          wa_pup              TYPE zpup,
          it_lens             TYPE STANDARD TABLE OF zlens,
          wa_lens             TYPE zlens,
          it_size1            TYPE STANDARD TABLE OF zsize1,
          wa_size1            TYPE zsize1,
          it_appearance1      TYPE STANDARD TABLE OF zappearance1,
          wa_appearance1      TYPE zappearance1,
          it_nfl              TYPE STANDARD TABLE OF znfl,
          wa_nfl              TYPE znfl,
          it_cdr              TYPE STANDARD TABLE OF zcdr,
          wa_cdr              TYPE zcdr,
          it_optic_other_com  TYPE STANDARD TABLE OF zoptic_other_comm,
          wa_optic_other_com  TYPE zoptic_other_comm,
          it_vessels          TYPE STANDARD TABLE OF zvessels,
          wa_vessels          TYPE zvessels,
          it_macu             TYPE STANDARD TABLE OF zmacu,
          wa_macu             TYPE zmacu,
          it_peri             TYPE STANDARD TABLE OF zperi,
          wa_peri             TYPE zperi,
          it_retina_other_com TYPE STANDARD TABLE OF zretina_other_com,
          wa_retina_other_com TYPE zretina_other_com,
          it_psych_abnrmfnd   TYPE STANDARD TABLE OF ty_psych_abnrmfnd,
          wa_psych_abnrmfnd   TYPE ty_psych_abnrmfnd,
          it_neuro_abnrmfnd   TYPE STANDARD TABLE OF ty_neuro_abnrmfnd,
          wa_neuro_abnrmfnd   TYPE ty_neuro_abnrmfnd,
          it_moti_abnrmfnd    TYPE STANDARD TABLE OF ty_moti_abnrmfnd,
          wa_moti_abnrmfnd    TYPE ty_moti_abnrmfnd,
          it_cover_abnrmfnd   TYPE STANDARD TABLE OF ty_cover_abnrmfnd,
          wa_cover_abnrmfnd   TYPE ty_cover_abnrmfnd,
          it_conf_abnrmfnd    TYPE STANDARD TABLE OF ty_conf_abnrmfnd,
          wa_conf_abnrmfnd    TYPE ty_conf_abnrmfnd,
          it_adn_abnrmfnd     TYPE STANDARD TABLE OF ty_adn_abnrmfnd,
          wa_adn_abnrmfnd     TYPE ty_adn_abnrmfnd,
          it_conj_abnrmfnd    TYPE STANDARD TABLE OF ty_conj_abnrmfnd,
          wa_conj_abnrmfnd    TYPE ty_conj_abnrmfnd,
          it_corn_abnrmfnd    TYPE STANDARD TABLE OF ty_corn_abnrmfnd,
          wa_corn_abnrmfnd    TYPE ty_corn_abnrmfnd,
          it_ante_abnrmfnd    TYPE STANDARD TABLE OF ty_ante_abnrmfnd,
          wa_ante_abnrmfnd    TYPE ty_ante_abnrmfnd,
          it_exam_abnrmfnd    TYPE STANDARD TABLE OF ty_exam_abnrmfnd,
          wa_exam_abnrmfnd    TYPE ty_exam_abnrmfnd,
          it_optic_abnrmfnd   TYPE STANDARD TABLE OF ty_optic_abnrmfnd,
          wa_optic_abnrmfnd   TYPE ty_optic_abnrmfnd,
          it_retina_abnrmfnd  TYPE STANDARD TABLE OF ty_retina_abnrmfnd,
          wa_retina_abnrmfnd  TYPE ty_retina_abnrmfnd,
          it_lens_abnrmfnd    TYPE STANDARD TABLE OF ty_lens_abnrmfnd,
          wa_lens_abnrmfnd    TYPE ty_lens_abnrmfnd.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
    ENTITY zopd_i_ophthalmology
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_ophthalmology_pdf).
    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
    ENTITY zopd_i_ophthalmology BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    LOOP AT lt_ophthalmology_pdf INTO DATA(wa_ophthal).

      SELECT SINGLE * FROM zeye_pres WHERE zuid EQ @wa_ophthal-zuid INTO @DATA(temp_ophthal).
      IF sy-subrc EQ 0.
        wa_final-opd_bill  = wa_ophthal-opdbill.
        wa_final-uhid      = wa_ophthal-patientid.
*        wa_final-patname   = wa_ophthal-patientname.
        wa_final-gender    = wa_ophthal-gender.
        wa_final-payername = wa_ophthal-payername.

        SELECT SINGLE * FROM zopd_bill WHERE opd_bill EQ @wa_ophthal-opdbill INTO @DATA(ls_opd_bill).
        SELECT SINGLE * FROM zclinic_book WHERE opd_id EQ @wa_ophthal-opdbill INTO @DATA(ls_opd_it).
        wa_final-doc_name = ls_opd_it-docname.


        wa_final-bill_date = ls_opd_bill-zdate.
        wa_final-vist_date = ls_opd_bill-zdate.

        SELECT SINGLE * FROM zpatient_reg WHERE customerid = @wa_ophthal-patientid INTO @DATA(wa_patient).
        CONCATENATE wa_patient-ztitle wa_patient-zfname wa_patient-zmname wa_patient-zlname INTO wa_final-patname SEPARATED BY space.


        DATA: e_months TYPE i,
              e_days   TYPE i,
              e_years  TYPE i,
              e_year   TYPE string,
              e_month  TYPE string,
              e_day    TYPE string.


        DATA(obj_class) = NEW zdate_to_age(  ).

        obj_class->date_to_age( EXPORTING i_from_date = wa_patient-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).


        e_year = e_years.
        e_month = e_months.
        e_day = e_days.

        IF wa_patient-zdob IS INITIAL.
          SHIFT wa_patient-zage LEFT DELETING LEADING '0'.
          CONCATENATE wa_patient-zage wa_patient-zage_unit INTO wa_final-pat_age SEPARATED BY space.
        ELSE.

          IF e_year IS INITIAL OR e_month IS INITIAL.
            CONCATENATE e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSEIF e_year IS INITIAL.
            CONCATENATE e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSE.
            CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.

          ENDIF.

        ENDIF.


        wa_final-chief_comp = wa_ophthal-chief_comp.
        wa_final-his_prest_illness = wa_ophthal-hist_prest_illness.
        wa_final-allergy = wa_ophthal-allergy.

        IF wa_ophthal-painscreening EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_ophthal-painscreening EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.

        wa_final-pain_score = wa_ophthal-painscore.

        IF wa_ophthal-painmanage EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_ophthal-painmanage EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        IF wa_ophthal-znutri_good EQ 'YES'.
          wa_final-nutri_yes = '1'.
          wa_final-nutri_no = '0'.
        ELSEIF wa_ophthal-znutri_good EQ 'NO'.
          wa_final-nutri_yes = '0'.
          wa_final-nutri_no = '1'.
        ENDIF.

        IF wa_ophthal-zdiabetes EQ 'YES'.
          wa_final-dia_yes = '1'.
          wa_final-dia_no = '0'.
        ELSEIF wa_ophthal-zdiabetes EQ 'NO'.
          wa_final-dia_yes = '0'.
          wa_final-dia_no = '1'.
        ENDIF.

        IF wa_ophthal-zhyper EQ 'YES'.
          wa_final-hyper_yes = '1'.
          wa_final-hyper_no = '0'.
        ELSEIF wa_ophthal-zhyper EQ 'NO'.
          wa_final-hyper_yes = '0'.
          wa_final-hyper_no = '1'.
        ENDIF.

        IF wa_ophthal-zcad EQ 'YES'.
          wa_final-cad_yes = '1'.
          wa_final-cad_no = '0'.
        ELSEIF wa_ophthal-zcad EQ 'NO'.
          wa_final-cad_yes = '0'.
          wa_final-cad_no = '1'.
        ENDIF.

        IF wa_ophthal-zsurgery EQ 'YES'.
          wa_final-surg_yes = '1'.
          wa_final-surg_no = '0'.
        ELSEIF wa_ophthal-zsurgery EQ 'NO'.
          wa_final-surg_yes = '0'.
          wa_final-surg_no = '1'.
        ENDIF.

        IF wa_ophthal-zfami_diab EQ 'YES'.
          wa_final-fami_dia_yes = '1'.
          wa_final-fami_dia_no = '0'.
        ELSEIF wa_ophthal-zfami_diab EQ 'NO'.
          wa_final-fami_dia_yes = '0'.
          wa_final-fami_dia_no = '1'.
        ENDIF.

        IF wa_ophthal-zfami_hyper EQ 'YES'.
          wa_final-fami_hyper_yes = '1'.
          wa_final-fami_hyper_no = '0'.
        ELSEIF wa_ophthal-zfami_hyper EQ 'NO'.
          wa_final-fami_hyper_yes = '0'.
          wa_final-fami_hyper_no = '1'.
        ENDIF.

        IF wa_ophthal-zfami_cad EQ 'YES'.
          wa_final-fami_cad_yes = '1'.
          wa_final-fami_cad_no = '0'.
        ELSEIF wa_ophthal-zfami_cad EQ 'NO'.
          wa_final-fami_cad_yes = '0'.
          wa_final-fami_cad_no = '1'.
        ENDIF.

        IF wa_ophthal-zfami_eye_dise EQ 'YES'.
          wa_final-fami_surg_yes = '1'.
          wa_final-fami_surg_no = '0'.
        ELSEIF wa_ophthal-zfami_eye_dise EQ 'NO'.
          wa_final-fami_surg_yes = '0'.
          wa_final-fami_surg_no = '1'.
        ENDIF.

*        wa_final-past_others = wa_ophthal-zfami_others.
        wa_final-fami_others = wa_ophthal-zfami_others.
        wa_final-appearance = wa_ophthal-zappearance.

        wa_final-social_hist = wa_ophthal-zsocial_hist.
        wa_final-current_medi = wa_ophthal-zcurr_medi.
        wa_final-sitting_blood = wa_ophthal-zphy_bp.
        wa_final-pulse_rate = wa_ophthal-zphy_hr.
        wa_final-respiration = wa_ophthal-zphy_rr.
        wa_final-temperature = wa_ophthal-zphy_temp.
        wa_final-height = wa_ophthal-zphy_ht.
        wa_final-weight = wa_ophthal-zphy_wt.
*        wa_final-other_systems = wa_ophthal-zosef.
        wa_final-pdfd = wa_ophthal-diagnosis.
*        wa_final-medi_adv = wa_ophthal-med_advice.
        wa_final-inv_plan = wa_ophthal-investigation.

        IF wa_ophthal-hospitalization EQ 'YES'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_ophthal-hospitalization EQ 'NO'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.

        wa_final-elos = wa_ophthal-elos.
        wa_final-curr_date = sys_date.
        wa_final-curr_time = systime_local.
        wa_final-remarks          = wa_ophthal-remarks.
        wa_final-if_other         = wa_ophthal-others.
        wa_final-flw_date         = wa_ophthal-fdate.

        IF wa_ophthal-zappa EQ 'YES'.
          wa_appa-appa_y = 'Yes'.
          wa_appa-appa_n = 'No'.
        ELSEIF wa_ophthal-zappa EQ 'NO'.
          wa_appa-appa_y = 'No'.
          wa_appa-appa_n = 'Yes'.
        ENDIF.

        IF wa_ophthal-zorient EQ 'YES'.
          wa_orient-ori_y = 'Yes'.
          wa_orient-ori_n = 'No'.
        ELSEIF wa_ophthal-zorient EQ 'NO'.
          wa_orient-ori_y = 'No'.
          wa_orient-ori_n = 'Yes'.
        ENDIF.

        IF wa_ophthal-ziji EQ 'YES'.
          wa_iji-iji_y = 'Yes'.
          wa_iji-iji_n = 'No'.
        ELSEIF wa_ophthal-ziji EQ 'NO'.
          wa_iji-iji_y = 'No'.
          wa_iji-iji_n = 'Yes'.
        ENDIF.

*        wa_final-psych_abnrmfnd = wa_ophthal-zphy_abnrmfnd.
        wa_psych_abnrmfnd-psych_abnrmfnd = wa_ophthal-zphy_abnrmfnd.

        IF wa_ophthal-zcni EQ 'YES'.
          wa_cni-cn_y = 'Yes'.
          wa_cni-cn_n = 'No'.
        ELSEIF wa_ophthal-zcni EQ 'NO'.
          wa_cni-cn_y = 'No'.
          wa_cni-cn_n = 'Yes'.
        ENDIF.

        IF wa_ophthal-znsd EQ 'YES'.
          wa_nsd-nsd_y = 'Yes'.
          wa_nsd-nsd_n = 'No'.
        ELSEIF wa_ophthal-znsd EQ 'NO'.
          wa_nsd-nsd_y = 'No'.
          wa_nsd-nsd_n = 'Yes'.
        ENDIF.

        IF wa_ophthal-dtris EQ 'YES'.
          wa_dtris-dtr_y = 'Yes'.
          wa_dtris-dtr_n = 'No'.
        ELSEIF wa_ophthal-dtris EQ 'NO'.
          wa_dtris-dtr_y = 'No'.
          wa_dtris-dtr_n = 'Yes'.
        ENDIF.

*        wa_final-neuro_abnrmfnd = wa_ophthal-zneoro_abnrmfnd.
        wa_neuro_abnrmfnd-neuro_abnrmfnd = wa_ophthal-zneoro_abnrmfnd.
        wa_final-neuro_other_comm = wa_ophthal-zother_comm.
        wa_final-uncorr_re = wa_ophthal-zuncorr_re.
        wa_final-uncorr_le = wa_ophthal-zuncorr_le.
        wa_final-corr_re = wa_ophthal-zcorr_re.
        wa_final-corr_le = wa_ophthal-zcorr_le.
        wa_final-acceptance = wa_ophthal-zvis_acpt.

        IF wa_ophthal-zocular_re EQ 'NORMAL'.
          wa_moti-mor_n = 'Yes'.
          wa_moti-mor_a = 'No'.
        ELSEIF wa_ophthal-zocular_re EQ 'ABNORMAL'.
          wa_moti-mor_n = 'No'.
          wa_moti-mor_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zocular_le EQ 'NORMAL'.
          wa_moti-mol_n = 'Yes'.
          wa_moti-mol_a = 'No'.
        ELSEIF wa_ophthal-zocular_le EQ 'ABNORMAL'.
          wa_moti-mol_n = 'No'.
          wa_moti-mol_a = 'Yes'.
        ENDIF.
*        wa_final-moti_abnrmfnd = wa_ophthal-zocular_abnrmfnd.
        wa_moti_abnrmfnd-moti_abnrmfnd = wa_ophthal-zocular_abnrmfnd.
        IF wa_ophthal-zcover_re EQ 'NORMAL'.
          wa_cover-covr_n = 'Yes'.
          wa_cover-covr_a = 'No'.
        ELSEIF wa_ophthal-zcover_re EQ 'ABNORMAL'.
          wa_cover-covr_n = 'No'.
          wa_cover-covr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zcover_le EQ 'NORMAL'.
          wa_cover-covl_n = 'Yes'.
          wa_cover-covl_a = 'No'.
        ELSEIF wa_ophthal-zcover_le EQ 'ABNORMAL'.
          wa_cover-covl_n = 'No'.
          wa_cover-covl_a = 'Yes'.
        ENDIF.

*        wa_final-cover_abnrmfnd = wa_ophthal-zcover_abnrmfnd.
        wa_cover_abnrmfnd-cover_abnrmfnd = wa_ophthal-zcover_abnrmfnd.

        IF wa_ophthal-zcon_re EQ 'NORMAL'.
          wa_conf-confr_n = 'Yes'.
          wa_conf-confr_a = 'No'.
        ELSEIF wa_ophthal-zcon_re EQ 'ABNORMAL'.
          wa_conf-confr_n = 'No'.
          wa_conf-confr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zcon_le EQ 'NORMAL'.
          wa_conf-confl_n = 'Yes'.
          wa_conf-confl_a = 'No'.
        ELSEIF wa_ophthal-zcon_le EQ 'ABNORMAL'.
          wa_conf-confl_n = 'No'.
          wa_conf-confl_a = 'Yes'.
        ENDIF.

*        wa_final-conf_abnrmfnd = wa_ophthal-zcon_abnrmfnd.
        wa_conf_abnrmfnd-conf_abnrmfnd = wa_ophthal-zcon_abnrmfnd.

        IF wa_ophthal-zadn_lid_re EQ 'NORMAL'.
          wa_lids-lidsr_n = 'Yes'.
          wa_lids-lidsr_a = 'No'.
        ELSEIF wa_ophthal-zadn_lid_re EQ 'ABNORMAL'.
          wa_lids-lidsr_n = 'No'.
          wa_lids-lidsr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_lid_le EQ 'NORMAL'.
          wa_lids-lidsl_n = 'Yes'.
          wa_lids-lidsl_a = 'No'.
        ELSEIF wa_ophthal-zadn_lid_le EQ 'ABNORMAL'.
          wa_lids-lidsl_n = 'No'.
          wa_lids-lidsl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_lg_re EQ 'NORMAL'.
          wa_lg-lgr_n = 'Yes'.
          wa_lg-lgr_a = 'No'.
        ELSEIF wa_ophthal-zadn_lg_re EQ 'ABNORMAL'.
          wa_lg-lgr_n = 'No'.
          wa_lg-lgr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_lg_le EQ 'NORMAL'.
          wa_lg-lgl_n = 'Yes'.
          wa_lg-lgl_a = 'No'.
        ELSEIF wa_ophthal-zadn_lg_le EQ 'ABNORMAL'.
          wa_lg-lgl_n = 'No'.
          wa_lg-lgl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_lds_re EQ 'NORMAL'.
          wa_lds-lsdr_n = 'Yes'.
          wa_lds-lsdr_a = 'No'.
        ELSEIF wa_ophthal-zadn_lds_re EQ 'ABNORMAL'.
          wa_lds-lsdr_n = 'No'.
          wa_lds-lsdr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_lds_le EQ 'NORMAL'.
          wa_lds-lsdl_n = 'Yes'.
          wa_lds-lsdl_a = 'No'.
        ELSEIF wa_ophthal-zadn_lds_le EQ 'ABNORMAL'.
          wa_lds-lsdl_n = 'No'.
          wa_lds-lsdl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_orbit_re EQ 'NORMAL'.
          wa_orbit-orr_n = 'Yes'.
          wa_orbit-orr_a = 'No'.
        ELSEIF wa_ophthal-zadn_orbit_re EQ 'ABNORMAL'.
          wa_orbit-orr_n = 'No'.
          wa_orbit-orr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_orbit_le EQ 'NORMAL'.
          wa_orbit-orl_n = 'Yes'.
          wa_orbit-orl_a = 'No'.
        ELSEIF wa_ophthal-zadn_orbit_le EQ 'ABNORMAL'.
          wa_orbit-orl_n = 'No'.
          wa_orbit-orl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_pln_r EQ 'YES'.
          wa_pln-plnr_n = 'Yes'.
          wa_pln-plnr_a = 'No'.
        ELSEIF wa_ophthal-zadn_pln_r EQ 'NO'.
          wa_pln-plnr_n = 'No'.
          wa_pln-plnr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zadn_pln_l EQ 'YES'.
          wa_pln-plnl_n = 'Yes'.
          wa_pln-plnl_a = 'No'.
        ELSEIF wa_ophthal-zadn_pln_l EQ 'NO'.
          wa_pln-plnl_n = 'No'.
          wa_pln-plnl_a = 'Yes'.
        ENDIF.

*        wa_final-adn_abnrmfnd = wa_ophthal-zadn_abnrmfnd.
        wa_adn_abnrmfnd-adn_abnrmfnd = wa_ophthal-zadn_abnrmfnd.
        IF wa_ophthal-zconj_re EQ 'NORMAL'.
          wa_conj-conjr_n = 'Yes'.
          wa_conj-conjr_a = 'No'.
        ELSEIF wa_ophthal-zconj_re EQ 'ABNORMAL'.
          wa_conj-conjr_n = 'No'.
          wa_conj-conjr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zconj_le EQ 'NORMAL'.
          wa_conj-conjl_n = 'Yes'.
          wa_conj-conjl_a = 'No'.
        ELSEIF wa_ophthal-zconj_le EQ 'ABNORMAL'.
          wa_conj-conjl_n = 'No'.
          wa_conj-conjl_a = 'Yes'.
        ENDIF.

*        wa_final-conj_abnrmfnd = wa_ophthal-zconj_abnrmfnd.
        wa_conj_abnrmfnd-conj_abnrmfnd = wa_ophthal-zconj_abnrmfnd.

        IF wa_ophthal-zcornea_re EQ 'NORMAL'.
          wa_corn-cornr_n = 'Yes'.
          wa_corn-cornr_a = 'No'.
        ELSEIF wa_ophthal-zcornea_re EQ 'ABNORMAL'.
          wa_corn-cornr_n = 'No'.
          wa_corn-cornr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zcornea_le EQ 'NORMAL'.
          wa_corn-cornl_n = 'Yes'.
          wa_corn-cornl_a = 'No'.
        ELSEIF wa_ophthal-zcornea_le EQ 'ABNORMAL'.
          wa_corn-cornl_n = 'No'.
          wa_corn-cornl_a = 'Yes'.
        ENDIF.

*        wa_final-corn_abnrmfnd = wa_ophthal-zcornea_other_comm.
        wa_corn_abnrmfnd-corn_abnrmfnd = wa_ophthal-zcornea_other_comm.
        wa_final-corn_re_abnrmfnd = wa_ophthal-zcornea_abnrmfnd.
        wa_final-corn_le_abnrmfnd = wa_ophthal-zcornea_abnrmfnd2.

        IF wa_ophthal-zante_re EQ 'NORMAL'.
          wa_ante-anter_n = 'Yes'.
          wa_ante-anter_a = 'No'.
        ELSEIF wa_ophthal-zante_re EQ 'ABNORMAL'.
          wa_ante-anter_n = 'No'.
          wa_ante-anter_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zante_le EQ 'NORMAL'.
          wa_ante-antel_n = 'Yes'.
          wa_ante-antel_a = 'No'.
        ELSEIF wa_ophthal-zante_le EQ 'ABNORMAL'.
          wa_ante-antel_n = 'No'.
          wa_ante-antel_a = 'Yes'.
        ENDIF.

*        wa_final-ante_abnrmfnd = wa_ophthal-zante_abnrmfnd.
        wa_ante_abnrmfnd-ante_abnrmfnd = wa_ophthal-zante_abnrmfnd.

        IF   wa_ophthal-zexam_lris_re EQ 'NORMAL'.
          wa_exam-examr_n = 'Yes'.
          wa_exam-examr_a = 'No'.
        ELSEIF wa_ophthal-zexam_lris_re EQ 'ABNORMAL'.
          wa_exam-examr_n = 'No'.
          wa_exam-examr_a = 'Yes'.
        ENDIF.

        IF   wa_ophthal-zexam_lris_le EQ 'NORMAL'.
          wa_exam-examl_n = 'Yes'.
          wa_exam-examl_a = 'No'.
        ELSEIF wa_ophthal-zexam_lris_le EQ 'ABNORMAL'.
          wa_exam-examl_n = 'No'.
          wa_exam-examl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zexam_pupil_re EQ 'NORMAL'.
          wa_pup-pur_n = 'Yes'.
          wa_pup-pur_a = 'No'.
        ELSEIF wa_ophthal-zexam_pupil_re EQ 'ABNORMAL'.
          wa_pup-pur_n = 'No'.
          wa_pup-pur_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zexam_pupil_le EQ 'NORMAL'.
          wa_pup-pul_n = 'Yes'.
          wa_pup-pul_a = 'No'.
        ELSEIF wa_ophthal-zexam_pupil_le EQ 'ABNORMAL'.
          wa_pup-pul_n = 'No'.
          wa_pup-pul_a = 'Yes'.
        ENDIF.

*        wa_final-exam_abnrmfnd = wa_ophthal-zexam_abnrmfnd.
        wa_exam_abnrmfnd-exam_abnrmfnd = wa_ophthal-zexam_abnrmfnd.

        IF wa_ophthal-zlens_re EQ 'NORMAL'.
          wa_lens-lensr_n = 'Yes'.
          wa_lens-lensr_a = 'No'.
        ELSEIF wa_ophthal-zlens_re EQ 'ABNORMAL'.
          wa_lens-lensr_n = 'No'.
          wa_lens-lensr_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zlens_le EQ 'NORMAL'.
          wa_lens-lensl_n = 'Yes'.
          wa_lens-lensl_a = 'No'.
        ELSEIF wa_ophthal-zlens_le EQ 'ABNORMAL'.
          wa_lens-lensl_n = 'No'.
          wa_lens-lensl_a = 'Yes'.
        ENDIF.

*        wa_final-lens_abnrmfnd = wa_ophthal-zlens_other_com.
        wa_lens_abnrmfnd-lens_abnrmfnd = wa_ophthal-zlens_other_com.
        wa_final-examr_abnrmfnd = wa_ophthal-zlens_re_abnrmfnd.
        wa_final-examl_abnrmfnd = wa_ophthal-zlens_le_abnrmfnd.
        wa_final-intra_pre_re = wa_ophthal-zintra_pres_re.
        wa_final-intra_pre_le = wa_ophthal-zintra_pres_le.

        IF wa_ophthal-zfund_exam EQ 'YES'.
          wa_final-dilated = '1'.
          wa_final-undilated = '0'.
        ELSEIF wa_ophthal-zfund_exam EQ 'NO'.
          wa_final-dilated = '0'.
          wa_final-undilated = '1'.
        ENDIF.

        IF wa_ophthal-zoptic_size_r EQ 'NORMAL'.
          wa_size1-sizr_n = 'Yes'.
          wa_size1-sizr_a = 'No'.
        ELSEIF wa_ophthal-zoptic_size_r EQ 'ABNORMAL'.
          wa_size1-sizr_n = 'No'.
          wa_size1-sizr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zoptic_size_l EQ 'NORMAL'.
          wa_size1-sizl_n = 'Yes'.
          wa_size1-sizl_a = 'No'.
        ELSEIF wa_ophthal-zoptic_size_l EQ 'ABNORMAL'.
          wa_size1-sizl_n = 'No'.
          wa_size1-sizl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zoptic_appea_r EQ 'NORMAL'.
          wa_appearance1-appar_n = 'Yes'.
          wa_appearance1-appar_a = 'No'.
        ELSEIF wa_ophthal-zoptic_appea_r EQ 'ABNORMAL'.
          wa_appearance1-appar_n = 'No'.
          wa_appearance1-appar_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zoptic_appea_l EQ 'NORMAL'.
          wa_appearance1-appal_n = 'Yes'.
          wa_appearance1-appal_a = 'No'.
        ELSEIF wa_ophthal-zoptic_appea_l EQ 'ABNORMAL'.
          wa_appearance1-appal_n = 'No'.
          wa_appearance1-appal_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zoptic_nfl_r EQ 'NORMAL'.
          wa_nfl-nflr_n = 'Yes'.
          wa_nfl-nflr_a = 'No'.
        ELSEIF wa_ophthal-zoptic_nfl_r EQ 'ABNORMAL'.
          wa_nfl-nflr_n = 'No'.
          wa_nfl-nflr_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zoptic_nfl_l EQ 'NORMAL'.
          wa_nfl-nfll_n = 'Yes'.
          wa_nfl-nfll_a = 'No'.
        ELSEIF wa_ophthal-zoptic_nfl_l EQ 'ABNORMAL'.
          wa_nfl-nfll_n = 'No'.
          wa_nfl-nfll_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zoptic_cd_r EQ 'NORMAL'.
          wa_cdr-cd_re = 'Yes'.
          wa_cdr-cd_le = 'No'.
        ELSEIF wa_ophthal-zoptic_cd_r EQ 'ABNORMAL'.
          wa_cdr-cd_re = 'No'.
          wa_cdr-cd_le = 'Yes'.
        ENDIF.

        wa_optic_other_com-optic_other_comm = wa_ophthal-zoptic_other_com.
*        wa_final-optic_abnrmfnd = wa_ophthal-zoptic_abnrmfnd.
        wa_optic_abnrmfnd-optic_abnrmfnd = wa_ophthal-zoptic_abnrmfnd.

        IF wa_ophthal-zretina_ves_re EQ 'NORMAL'.
          wa_vessels-vesr_n = 'Yes'.
          wa_vessels-vesr_a = 'No'.
        ELSEIF wa_ophthal-zretina_ves_re EQ 'ABNORMAL'.
          wa_vessels-vesr_n = 'No'.
          wa_vessels-vesr_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zretina_ves_le EQ 'NORMAL'.
          wa_vessels-vesl_n = 'Yes'.
          wa_vessels-vesl_a = 'No'.
        ELSEIF wa_ophthal-zretina_ves_le EQ 'ABNORMAL'.
          wa_vessels-vesl_n = 'No'.
          wa_vessels-vesl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zretina_mas_re EQ 'NORMAL'.
          wa_macu-masr_n = 'Yes'.
          wa_macu-masr_a = 'No'.
        ELSEIF wa_ophthal-zretina_mas_re EQ 'ABNORMAL'.
          wa_macu-masr_n = 'No'.
          wa_macu-masr_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zretina_mas_re EQ 'NORMAL'.
          wa_macu-masl_n = 'Yes'.
          wa_macu-masl_a = 'No'.
        ELSEIF wa_ophthal-zretina_mas_re EQ 'ABNORMAL'.
          wa_macu-masl_n = 'No'.
          wa_macu-masl_a = 'Yes'.
        ENDIF.

        IF wa_ophthal-zretina_peri_re EQ 'NORMAL'.
          wa_peri-perr_n = 'Yes'.
          wa_peri-perr_a = 'No'.
        ELSEIF wa_ophthal-zretina_peri_re EQ 'ABNORMAL'.
          wa_peri-perr_n = 'No'.
          wa_peri-perr_a = 'Yes'.
        ENDIF.
        IF wa_ophthal-zretina_peri_le EQ 'NORMAL'.
          wa_peri-perl_n = 'Yes'.
          wa_peri-perl_a = 'No'.
        ELSEIF wa_ophthal-zretina_peri_le EQ 'ABNORMAL'.
          wa_peri-perl_n = 'No'.
          wa_peri-perl_a = 'Yes'.
        ENDIF.

        wa_retina_other_com-retina_other_comm = wa_ophthal-zretina_other_com.
*        wa_final-retina_abnrmfnd = wa_ophthal-zretina_abnrmfnd.
        wa_retina_abnrmfnd-retina_abnrmfnd = wa_ophthal-zretina_abnrmfnd.

        SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_ophthal-zcreatedby INTO @wa_final-signature.

        APPEND wa_appa TO it_appa.
        CLEAR: wa_appa.
        APPEND wa_orient TO it_orient.
        CLEAR: wa_orient.
        APPEND wa_iji TO it_iji.
        CLEAR: wa_iji.
        APPEND wa_cni TO it_cni.
        CLEAR: wa_cni.
        APPEND wa_nsd TO it_nsd.
        CLEAR: wa_nsd.
        APPEND wa_dtris TO it_dtris.
        CLEAR: wa_dtris.
        APPEND wa_moti TO it_moti.
        CLEAR: wa_moti.
        APPEND wa_cover TO it_cover.
        CLEAR: wa_cover.
        APPEND wa_conf TO it_conf.
        CLEAR: wa_conf.
        APPEND wa_lids TO it_lids.
        CLEAR: wa_lids.
        APPEND wa_lg TO it_lg.
        CLEAR: wa_lg.
        APPEND wa_lds TO it_lds.
        CLEAR: wa_lds.
        APPEND wa_orbit TO it_orbit.
        CLEAR: wa_orbit.
        APPEND wa_pln TO it_pln.
        CLEAR: wa_pln.
        APPEND wa_conj TO it_conj.
        CLEAR: wa_conj.
        APPEND wa_corn TO it_corn.
        CLEAR: wa_corn.
        APPEND wa_ante TO it_ante.
        CLEAR: wa_ante.
        APPEND wa_exam TO it_exam.
        CLEAR: wa_exam.
        APPEND wa_pup TO it_pup.
        CLEAR: wa_pup.
        APPEND wa_lens TO it_lens.
        CLEAR: wa_lens.
        APPEND wa_size1 TO it_size1.
        CLEAR: wa_size1.
        APPEND wa_appearance1 TO it_appearance1.
        CLEAR: wa_appearance1.
        APPEND wa_nfl TO it_nfl.
        CLEAR: wa_nfl.
        APPEND wa_cdr TO it_cdr.
        CLEAR: wa_cdr.
        APPEND wa_optic_other_com TO it_optic_other_com.
        CLEAR: wa_optic_other_com.
        APPEND wa_vessels TO it_vessels.
        CLEAR: wa_vessels.
        APPEND wa_macu TO it_macu.
        CLEAR: wa_macu.
        APPEND wa_peri TO it_peri.
        CLEAR: wa_peri.
        APPEND wa_retina_other_com TO it_retina_other_com.
        CLEAR: wa_retina_other_com.
        APPEND wa_psych_abnrmfnd TO it_psych_abnrmfnd.
        CLEAR: wa_psych_abnrmfnd.
        APPEND wa_neuro_abnrmfnd TO it_neuro_abnrmfnd.
        CLEAR: wa_neuro_abnrmfnd.
        APPEND wa_moti_abnrmfnd TO it_moti_abnrmfnd.
        CLEAR: wa_moti_abnrmfnd.
        APPEND wa_cover_abnrmfnd TO it_cover_abnrmfnd.
        CLEAR: wa_cover_abnrmfnd.
        APPEND wa_conf_abnrmfnd TO it_conf_abnrmfnd.
        CLEAR: wa_conf_abnrmfnd.
        APPEND wa_adn_abnrmfnd TO it_adn_abnrmfnd.
        CLEAR: wa_adn_abnrmfnd.
        APPEND wa_conj_abnrmfnd TO it_conj_abnrmfnd.
        CLEAR: wa_conj_abnrmfnd.
        APPEND wa_corn_abnrmfnd TO it_corn_abnrmfnd.
        CLEAR: wa_corn_abnrmfnd.
        APPEND wa_ante_abnrmfnd TO it_ante_abnrmfnd.
        CLEAR: wa_ante_abnrmfnd.
        APPEND wa_exam_abnrmfnd TO it_exam_abnrmfnd.
        CLEAR: wa_exam_abnrmfnd.
        APPEND wa_optic_abnrmfnd TO it_optic_abnrmfnd.
        CLEAR: wa_optic_abnrmfnd.
        APPEND wa_retina_abnrmfnd TO  it_retina_abnrmfnd.
        CLEAR: wa_retina_abnrmfnd.
        APPEND wa_lens_abnrmfnd TO it_lens_abnrmfnd.
        CLEAR: wa_lens_abnrmfnd.

        SORT it_med_pdf BY slno.
        DATA(note_flag) = 1.
        LOOP AT it_med_pdf INTO DATA(wa_med).
          wa_medicine-medicine_name = wa_med-medcinname.
          wa_medicine-route = wa_med-route.
          wa_medicine-dosage = wa_med-dosage.
          wa_medicine-value = wa_med-value.
          wa_medicine-duration = wa_med-duration.
          wa_medicine-when = wa_med-zwhen.
          IF wa_med-note IS NOT INITIAL.
            IF note_flag = 1.
              wa_note-notetxt = 'NOTE :'.
              note_flag += 1.
            ENDIF.
            CONCATENATE wa_med-medcinname ':' wa_med-note INTO wa_note-notevalue SEPARATED BY space.
            APPEND wa_note TO it_note.
            CLEAR:  wa_note.
          ENDIF.
          APPEND wa_medicine TO it_medicine.
          CLEAR: wa_medicine.
        ENDLOOP.


        MOVE-CORRESPONDING it_appa TO wa_final-appa.
        MOVE-CORRESPONDING it_orient TO wa_final-orient.
        MOVE-CORRESPONDING it_iji TO wa_final-iji.
        MOVE-CORRESPONDING it_cni TO wa_final-cni.
        MOVE-CORRESPONDING it_nsd TO wa_final-nsd.
        MOVE-CORRESPONDING it_dtris TO wa_final-dtris.
        MOVE-CORRESPONDING it_moti TO wa_final-moti.
        MOVE-CORRESPONDING it_cover TO wa_final-cover.
        MOVE-CORRESPONDING it_conf TO wa_final-conf.
        MOVE-CORRESPONDING it_lids TO wa_final-lids.
        MOVE-CORRESPONDING it_lg TO wa_final-lg.
        MOVE-CORRESPONDING it_orbit TO wa_final-orbit.
        MOVE-CORRESPONDING it_lds TO wa_final-lds.
        MOVE-CORRESPONDING it_pln TO wa_final-pln.
        MOVE-CORRESPONDING it_conj TO wa_final-conj.
        MOVE-CORRESPONDING it_corn TO wa_final-corn.
        MOVE-CORRESPONDING it_ante TO wa_final-ante.
        MOVE-CORRESPONDING it_exam TO wa_final-exam.
        MOVE-CORRESPONDING it_pup TO wa_final-pup.
        MOVE-CORRESPONDING it_lens TO wa_final-lens.
        MOVE-CORRESPONDING it_size1 TO wa_final-size1.
        MOVE-CORRESPONDING it_appearance1 TO wa_final-appearance1.
        MOVE-CORRESPONDING it_nfl TO wa_final-nfl.
        MOVE-CORRESPONDING it_cdr TO wa_final-cdr.
        MOVE-CORRESPONDING it_optic_other_com TO wa_final-optic_other_com.
        MOVE-CORRESPONDING it_vessels TO wa_final-vessels.
        MOVE-CORRESPONDING it_macu TO wa_final-macu.
        MOVE-CORRESPONDING it_peri TO wa_final-peri.
        MOVE-CORRESPONDING it_retina_other_com TO wa_final-retina_other_com.
        MOVE-CORRESPONDING it_psych_abnrmfnd TO wa_final-psych_abnrmfnd.
        MOVE-CORRESPONDING it_neuro_abnrmfnd TO wa_final-neuro_abnrmfnd.
        MOVE-CORRESPONDING it_moti_abnrmfnd TO wa_final-moti_abnrmfnd.
        MOVE-CORRESPONDING it_cover_abnrmfnd TO wa_final-cover_abnrmfnd.
        MOVE-CORRESPONDING it_conf_abnrmfnd TO wa_final-conf_abnrmfnd.
        MOVE-CORRESPONDING it_adn_abnrmfnd TO wa_final-adn_abnrmfnd.
        MOVE-CORRESPONDING it_conj_abnrmfnd TO wa_final-conj_abnrmfnd.
        MOVE-CORRESPONDING it_corn_abnrmfnd TO wa_final-corn_abnrmfnd.
        MOVE-CORRESPONDING it_ante_abnrmfnd TO wa_final-ante_abnrmfnd.
        MOVE-CORRESPONDING it_exam_abnrmfnd TO wa_final-exam_abnrmfnd.
        MOVE-CORRESPONDING it_optic_abnrmfnd TO wa_final-optic_abnrmfnd.
        MOVE-CORRESPONDING it_retina_abnrmfnd TO wa_final-retina_abnrmfnd.
        MOVE-CORRESPONDING it_lens_abnrmfnd TO wa_final-lens_abnrmfnd.
        MOVE-CORRESPONDING it_medicine TO wa_final-medicine.
        MOVE-CORRESPONDING it_note TO wa_final-note.


        wa_final-remarks = wa_ophthal-remarks.
        wa_final-follow_date = wa_ophthal-fdate.
        wa_final-investigation = wa_ophthal-investigation.


        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_ophthal-zcreatedby INTO @DATA(user_details).
*        SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_ophthal-opdbill INTO @DATA(cliic_booking).
        DATA docid TYPE zdoc_visit_id.
        docid = user_details-doctorid.
        DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
        INTO @DATA(doc_details).
        wa_final-degree  = doc_details-doctordegree.
        wa_final-registration  = doc_details-doctorreg.
        wa_final-doctor_name  = doc_details-doctorname.



        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_ophthalmology_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.

        http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                     ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                     ).
        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_rcpt) =
              cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

            DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .

            "adding headers
            DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
            lo_web_http_request_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'token_type' value = 'bearer' )
             ) ).


            " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
            lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
            i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).


            DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
            DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
            DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).


            DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
            DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).

            http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
                                  ).
            LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
              lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
                                                          i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
            ENDLOOP.
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).

            "set request method and execute request
            DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
            DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
            DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
            DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).

        LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).

          IF sy-tabix EQ 1.
            SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
            DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
            w_len_rcpt = w_len_rcpt - 1.
*        subtract 1 from W_LEN.
            DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
*        DATA(Bearer_token) = 'Bearer' <token>
            CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.

          ENDIF.

        ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN wa_patient-zloc_detl = 'KOLKATA'
                                           THEN 'ophthalmology'
                                          WHEN wa_patient-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_OPTHALMOLOGY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_rcpt) = cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ophthalmology' ).

            CLEAR lv_endpoint1.

            "create HTTP client by destination
            DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

            "adding headers
            DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
            lo_web_http_request2_rcpt->set_header_fields( VALUE #(
(  name = if_web_http_header=>authorization value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = if_web_http_header=>accept value = 'application/json' )
) ).

            "set request method and execute request
            DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
            DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).


            DATA lr_data_rcpt TYPE REF TO data.
            lr_data_rcpt = /ui2/cl_json=>generate(
              json        = lv_response2_rcpt
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_rcpt IS BOUND.
              ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
              __json2abap(
                EXPORTING
                  ir_input_data = <data_rcpt>
                CHANGING
                  cr_abap_data  = rs_form
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.

            DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint2 ).
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ophthalmology/templates/ophthalmology' ).

            CLEAR lv_endpoint2.

            "create HTTP client by destination
            DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

            "adding headers
            DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
            lo_web_http_request3_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = 'Accept' value = 'application/json' )
(  name = 'Content-Type' value = 'application/json' )
) ).

            TRY.
              lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

            ENDTRY.
            "set request method and execute request
            TRY.
                DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
              CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).

            ENDTRY.
            DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        DATA lr_data2_rcpt TYPE REF TO data.
        lr_data2_rcpt = /ui2/cl_json=>generate(
          json        = lv_response3_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data2_rcpt IS BOUND.
          ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
          __json2abap(
            EXPORTING
              ir_input_data = <data2_rcpt>
            CHANGING
              cr_abap_data  = rs_template
          ).
        ENDIF.

        DATA(ls_output) = lo_xml_conv->get_output(  ).

        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*               iv_pq_name      = 'PRINT_QUEUE'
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

        wa_ophthal-attachment = lv_pdf.
        wa_ophthal-mimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_ophthal-opdbill '.PDF' INTO wa_ophthal-filename.

        MODIFY lt_ophthalmology_pdf FROM wa_ophthal TRANSPORTING attachment mimetype filename WHERE zuid EQ wa_ophthal-zuid.
*
*        MODIFY ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
*        ENTITY zopd_i_ophthalmology
*        UPDATE FIELDS ( attachment mimetype filename )
*        WITH CORRESPONDING #( lt_ophthalmology_pdf )
*        REPORTED DATA(report_pdf)
*        FAILED DATA(failed_pdf).

        MODIFY ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
      ENTITY zopd_i_ophthalmology
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( lt_ophthalmology_pdf )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

        "Read changed data for action result
        READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
        ENTITY zopd_i_ophthalmology
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(dis).

        result = VALUE #( FOR diss IN dis
                 ( %tky   = diss-%tky
                   %param = diss ) ).

      ENDIF.

    ENDLOOP.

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

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zeye_pres_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_m TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zeye_pres_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.


        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_opthalmology_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPHTHAL'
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

    IF  requested_authorizations-%update = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-ophthal = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-ophthal =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-ophthal =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

  ENDMETHOD.
**********************************************************************

  METHOD fetchdata.


    READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
     ENTITY zopd_i_ophthalmology
     ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zeye_pres
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
        ENTITY zopd_i_ophthalmology BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zeye_pres_med
        WHERE opd_bill = @ls_card-opdbill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
           ENTITY zopd_i_ophthalmology
           UPDATE FIELDS ( chief_comp
                           hist_prest_illness
                           painscreening
                           painscore
                           painmanage
                           zdiabetes
                           zhyper
                           zcad
                           zsurgery
                           zfami_diab
                           zfami_hyper
                           zfami_cad
                           zfami_eye_dise
                           zfami_others
                           zsocial_hist
                           zcurr_medi
                           znutri_good
                           zappearance
                           zappa
                           zorient
                           ziji
                           zphy_abnrmfnd
                           zcni
                           znsd
                           dtris
                           zneoro_abnrmfnd
                           zother_comm
                           zuncorr_re
                           zuncorr_le
                           zcorr_re
                           zcorr_le
                           zvis_acpt
                           zocular_re
                           zocular_le
                           zocular_abnrmfnd
                           zcover_re
                           zcover_le
                           zcover_abnrmfnd
                           zcon_re
                           zcon_le
                           zcon_abnrmfnd
                           zadn_lid_re
                           zadn_lid_le
                           zadn_lg_re
                           zadn_lg_le
                           zadn_lds_re
                           zadn_lds_le
                           zadn_orbit_re
                           zadn_orbit_le
                           zadn_pln_r
                           zadn_pln_l
                           zadn_abnrmfnd
                           zconj_re
                           zconj_le
                           zconj_abnrmfnd
                           zcornea_re
                           zcornea_le
                           zcornea_other_comm
                           zcornea_abnrmfnd
                           zcornea_abnrmfnd2
                           zante_re
                           zante_le
                           zante_abnrmfnd
                           zexam_lris_re
                           zexam_lris_le
                           zexam_pupil_re
                           zexam_pupil_le
                           zexam_abnrmfnd
                           zlens_re
                           zlens_le
                           zlens_other_com
                           zlens_re_abnrmfnd
                           zlens_le_abnrmfnd
                           zintra_pres_re
                           zintra_pres_le
                           zfund_exam
                           zoptic_size_r
                           zoptic_size_l
                           zoptic_appea_r
                           zoptic_appea_l
                           zoptic_nfl_r
                           zoptic_nfl_l
                           zoptic_cd_r
                           zoptic_cd_l
                           zoptic_other_com
                           zoptic_abnrmfnd
                           zretina_ves_re
                           zretina_ves_le
                           zretina_mas_re
                           zretina_mas_le
                           zretina_peri_re
                           zretina_peri_le
                           zretina_other_com
                           zretina_abnrmfnd
                           diagnosis
                           investigation
                           med_advice
                           hospitalization
                           elos
                           remarks
                           allergy
                           others
                           fdate )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           chief_comp = ls_card-chief_comp
                           hist_prest_illness = ls_card-hist_prest_illness
                           painscreening = ls_card-painscreening
                           painscore = ls_card-painscore
                           painmanage = ls_card-painmanage
                           zdiabetes = ls_card-zdiabetes
                           zhyper = ls_card-zhyper
                           zcad = ls_card-zcad
                           zsurgery = ls_card-zsurgery
                           zfami_diab = ls_card-zfami_diab
                           zfami_hyper = ls_card-zfami_hyper
                           zfami_cad = ls_card-zfami_cad
                           zfami_eye_dise = ls_card-zfami_eye_dise
                           zfami_others = ls_card-zfami_others
                           zsocial_hist = ls_card-zsocial_hist
                           zcurr_medi = ls_card-zcurr_medi
                           znutri_good = ls_card-znutri_good
                           zappearance = ls_card-zappearance
                           zappa = ls_card-zappa
                           zorient = ls_card-zorient
                           ziji = ls_card-ziji
                           zphy_abnrmfnd = ls_card-zphy_abnrmfnd
                           zcni = ls_card-zcni
                           znsd = ls_card-znsd
                           dtris = ls_card-dtris
                           zneoro_abnrmfnd = ls_card-zneoro_abnrmfnd
                           zother_comm = ls_card-zother_comm
                           zuncorr_re = ls_card-zuncorr_re
                           zuncorr_le = ls_card-zuncorr_le
                           zcorr_re = ls_card-zcorr_re
                           zcorr_le = ls_card-zcorr_le
                           zvis_acpt = ls_card-zvis_acpt
                           zocular_re = ls_card-zocular_re
                           zocular_le = ls_card-zocular_le
                           zocular_abnrmfnd = ls_card-zocular_abnrmfnd
                           zcover_re = ls_card-zcover_re
                           zcover_le = ls_card-zcover_le
                           zcover_abnrmfnd = ls_card-zcover_abnrmfnd
                           zcon_re = ls_card-zcon_re
                           zcon_le = ls_card-zcon_le
                           zcon_abnrmfnd = ls_card-zcon_abnrmfnd
                           zadn_lid_re = ls_card-zadn_lid_re
                           zadn_lid_le = ls_card-zadn_lid_le
                           zadn_lg_re = ls_card-zadn_lg_re
                           zadn_lg_le = ls_card-zadn_lg_le
                           zadn_lds_re = ls_card-zadn_lds_re
                           zadn_lds_le = ls_card-zadn_lds_le
                           zadn_orbit_re = ls_card-zadn_orbit_re
                           zadn_orbit_le = ls_card-zadn_orbit_le
                           zadn_pln_r = ls_card-zadn_pln_r
                           zadn_pln_l = ls_card-zadn_pln_l
                           zadn_abnrmfnd = ls_card-zadn_abnrmfnd
                           zconj_re = ls_card-zconj_re
                           zconj_le = ls_card-zconj_le
                           zconj_abnrmfnd = ls_card-zconj_abnrmfnd
                           zcornea_re = ls_card-zcornea_re
                           zcornea_le = ls_card-zcornea_le
                           zcornea_other_comm = ls_card-zcornea_other_comm
                           zcornea_abnrmfnd = ls_card-zcornea_abnrmfnd
                           zcornea_abnrmfnd2 = ls_card-zcornea_abnrmfnd2
                           zante_re = ls_card-zante_re
                           zante_le = ls_card-zconj_le
                           zante_abnrmfnd = ls_card-zante_abnrmfnd
                           zexam_lris_re = ls_card-zexam_lris_re
                           zexam_lris_le = ls_card-zexam_lris_le
                           zexam_pupil_re = ls_card-zexam_pupil_re
                           zexam_pupil_le = ls_card-zexam_pupil_le
                           zexam_abnrmfnd = ls_card-zexam_abnrmfnd
                           zlens_re = ls_card-zlens_re
                           zlens_le = ls_card-zlens_le
                           zlens_other_com = ls_card-zlens_other_com
                           zlens_re_abnrmfnd = ls_card-zlens_re_abnrmfnd
                           zlens_le_abnrmfnd = ls_card-zlens_le_abnrmfnd
                           zintra_pres_re = ls_card-zintra_pres_re
                           zintra_pres_le = ls_card-zintra_pres_le
                           zfund_exam = ls_card-zfund_exam
                           zoptic_size_r = ls_card-zoptic_size_r
                           zoptic_size_l = ls_card-zoptic_size_l
                           zoptic_appea_r = ls_card-zoptic_appea_r
                           zoptic_appea_l = ls_card-zoptic_appea_l
                           zoptic_nfl_r = ls_card-zoptic_nfl_r
                           zoptic_nfl_l = ls_card-zoptic_nfl_l
                           zoptic_cd_r = ls_card-zoptic_cd_r
                           zoptic_cd_l = ls_card-zoptic_cd_l
                           zoptic_other_com = ls_card-zoptic_other_com
                           zoptic_abnrmfnd = ls_card-zoptic_abnrmfnd
                           zretina_ves_re = ls_card-zretina_ves_re
                           zretina_ves_le = ls_card-zretina_ves_le
                           zretina_mas_re = ls_card-zretina_mas_re
                           zretina_mas_le = ls_card-zretina_mas_le
                           zretina_peri_re = ls_card-zretina_peri_re
                           zretina_peri_le = ls_card-zretina_peri_le
                           zretina_other_com = ls_card-zretina_other_com
                           zretina_abnrmfnd = ls_card-zretina_abnrmfnd
                           diagnosis = ls_card-diagnosis
                           investigation = ls_card-investigation
                           med_advice = ls_card-med_advice
                           hospitalization = ls_card-hospitalization
                           elos = ls_card-elos
                           remarks = ls_card-remarks
                           allergy = ls_card-allergy
                           others = ls_card-others
                           fdate = ls_card-fdate


                       %control  = VALUE #(
                          chief_comp         = if_abap_behv=>mk-on
                           hist_prest_illness = if_abap_behv=>mk-on
                           painscreening = if_abap_behv=>mk-on
                           painscore          = if_abap_behv=>mk-on
                           painmanage         = if_abap_behv=>mk-on
                           zdiabetes          = if_abap_behv=>mk-on
                           zhyper             = if_abap_behv=>mk-on
                           zcad               = if_abap_behv=>mk-on
                           zsurgery           = if_abap_behv=>mk-on
                           zfami_diab         = if_abap_behv=>mk-on
                           zfami_hyper         = if_abap_behv=>mk-on
                           zfami_cad          = if_abap_behv=>mk-on
                           zfami_eye_dise     = if_abap_behv=>mk-on
                           zfami_others       = if_abap_behv=>mk-on
                           zsocial_hist       = if_abap_behv=>mk-on
                           zcurr_medi          = if_abap_behv=>mk-on
                           znutri_good        = if_abap_behv=>mk-on
                           zappearance        = if_abap_behv=>mk-on
                           zappa              = if_abap_behv=>mk-on
                           zorient            = if_abap_behv=>mk-on
                           ziji               = if_abap_behv=>mk-on
                           zphy_abnrmfnd      = if_abap_behv=>mk-on
                           zcni               = if_abap_behv=>mk-on
                           znsd               = if_abap_behv=>mk-on
                           dtris              = if_abap_behv=>mk-on
                           zneoro_abnrmfnd    = if_abap_behv=>mk-on
                           zother_comm        = if_abap_behv=>mk-on
                           zuncorr_re          = if_abap_behv=>mk-on
                           zuncorr_le        = if_abap_behv=>mk-on
                           zcorr_re          = if_abap_behv=>mk-on
                           zcorr_le          = if_abap_behv=>mk-on
                           zvis_acpt         = if_abap_behv=>mk-on
                           zocular_re        = if_abap_behv=>mk-on
                           zocular_le        = if_abap_behv=>mk-on
                           zocular_abnrmfnd   = if_abap_behv=>mk-on
                           zcover_re         = if_abap_behv=>mk-on
                           zcover_le        = if_abap_behv=>mk-on
                           zcover_abnrmfnd   = if_abap_behv=>mk-on
                           zcon_re          = if_abap_behv=>mk-on
                           zcon_le          = if_abap_behv=>mk-on
                           zcon_abnrmfnd    = if_abap_behv=>mk-on
                           zadn_lid_re      = if_abap_behv=>mk-on
                           zadn_lid_le      = if_abap_behv=>mk-on
                           zadn_lg_re       = if_abap_behv=>mk-on
                           zadn_lg_le        = if_abap_behv=>mk-on
                           zadn_lds_re      = if_abap_behv=>mk-on
                           zadn_lds_le      = if_abap_behv=>mk-on
                           zadn_orbit_re    = if_abap_behv=>mk-on
                           zadn_orbit_le    = if_abap_behv=>mk-on
                           zadn_pln_r       = if_abap_behv=>mk-on
                           zadn_pln_l       = if_abap_behv=>mk-on
                           zadn_abnrmfnd    = if_abap_behv=>mk-on
                           zconj_re         = if_abap_behv=>mk-on
                           zconj_le         = if_abap_behv=>mk-on
                           zconj_abnrmfnd   = if_abap_behv=>mk-on
                           zcornea_re       = if_abap_behv=>mk-on
                           zcornea_le       = if_abap_behv=>mk-on
                           zcornea_other_comm = if_abap_behv=>mk-on
                           zcornea_abnrmfnd   = if_abap_behv=>mk-on
                           zcornea_abnrmfnd2   = if_abap_behv=>mk-on
                           zante_re           = if_abap_behv=>mk-on
                           zante_le          = if_abap_behv=>mk-on
                           zante_abnrmfnd    = if_abap_behv=>mk-on
                           zexam_lris_re     = if_abap_behv=>mk-on
                           zexam_lris_le     = if_abap_behv=>mk-on
                           zexam_pupil_re    = if_abap_behv=>mk-on
                           zexam_pupil_le    = if_abap_behv=>mk-on
                           zexam_abnrmfnd    = if_abap_behv=>mk-on
                           zlens_re          = if_abap_behv=>mk-on
                           zlens_le          = if_abap_behv=>mk-on
                           zlens_other_com   = if_abap_behv=>mk-on
                           zlens_re_abnrmfnd  = if_abap_behv=>mk-on
                           zlens_le_abnrmfnd  = if_abap_behv=>mk-on
                           zintra_pres_re    = if_abap_behv=>mk-on
                           zintra_pres_le    = if_abap_behv=>mk-on
                           zfund_exam        = if_abap_behv=>mk-on
                           zoptic_size_r     = if_abap_behv=>mk-on
                           zoptic_size_l     = if_abap_behv=>mk-on
                           zoptic_appea_r    = if_abap_behv=>mk-on
                           zoptic_appea_l    = if_abap_behv=>mk-on
                           zoptic_nfl_r      = if_abap_behv=>mk-on
                           zoptic_nfl_l      = if_abap_behv=>mk-on
                           zoptic_cd_r       = if_abap_behv=>mk-on
                           zoptic_cd_l       = if_abap_behv=>mk-on
                           zoptic_other_com  = if_abap_behv=>mk-on
                           zoptic_abnrmfnd   = if_abap_behv=>mk-on
                           zretina_ves_re    = if_abap_behv=>mk-on
                           zretina_ves_le    = if_abap_behv=>mk-on
                           zretina_mas_re    = if_abap_behv=>mk-on
                           zretina_mas_le    = if_abap_behv=>mk-on
                           zretina_peri_re   = if_abap_behv=>mk-on
                           zretina_peri_le   = if_abap_behv=>mk-on
                           zretina_other_com  = if_abap_behv=>mk-on
                           zretina_abnrmfnd  = if_abap_behv=>mk-on
                           diagnosis         = if_abap_behv=>mk-on
                           investigation     = if_abap_behv=>mk-on
                           med_advice        = if_abap_behv=>mk-on
                           hospitalization   = if_abap_behv=>mk-on
                           elos              = if_abap_behv=>mk-on
                           remarks            = if_abap_behv=>mk-on
                           allergy            = if_abap_behv=>mk-on
                           others             = if_abap_behv=>mk-on
                           fdate             = if_abap_behv=>mk-on

                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid      = wa_data-zuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.


        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zopd_i_ophthalmology IN LOCAL MODE
          ENTITY zopd_i_ophthalmology
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        medcinname = ls_c-medcinname
                        route      = ls_c-route
                        dosage     = ls_c-dosage
                        value      = ls_c-value
                        duration   = ls_c-duration
                        zwhen      = ls_c-zwhen
                        note       = ls_c-note
                        %control = VALUE #(
                          medcinname = if_abap_behv=>mk-on
                          route      = if_abap_behv=>mk-on
                          dosage     = if_abap_behv=>mk-on
                          value      = if_abap_behv=>mk-on
                          duration   = if_abap_behv=>mk-on
                          zwhen      = if_abap_behv=>mk-on
                          note       = if_abap_behv=>mk-on
                        )
                      )
                    )
                  )
              )
          REPORTED DATA(it_reported)
          FAILED DATA(it_failed)
          MAPPED DATA(it_mapped).


      ENDIF.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
