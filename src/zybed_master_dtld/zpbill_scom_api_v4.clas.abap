"! <p class="shorttext synchronized">Consumption model for client proxy - generated</p>
"! This class has been generated based on the metadata with namespace
"! <em>com.sap.gateway.srvd.zhims_c_zipd_fbill_hdr_sd.v0001</em>
CLASS zpbill_scom_api_v4 DEFINITION
  PUBLIC
  INHERITING FROM /iwbep/cl_v4_abs_pm_model_prov
  CREATE PUBLIC.

  PUBLIC SECTION. "need to import again

    TYPES:
      "! <p class="shorttext synchronized">Types for "OData Primitive Types"</p>
      BEGIN OF tys_types_for_prim_types,
        "! Used for primitive type PRESERVE_CHANGES
        preserve_changes TYPE abap_bool,
      END OF tys_types_for_prim_types.

    TYPES:
      "! <p class="shorttext synchronized">Types for primitive collection fields</p>
      BEGIN OF tys_types_for_prim_colls,
        "! additionalTargets
        "! Used for TYS_SAP_MESSAGE-ADDITIONAL_TARGETS
        additional_targets TYPE string,
      END OF tys_types_for_prim_colls.

    TYPES:
      "! <p class="shorttext synchronized">EntityControl</p>
      BEGIN OF tys_entity_control,
        "! Deletable
        deletable TYPE abap_bool,
        "! Updatable
        updatable TYPE abap_bool,
      END OF tys_entity_control,
      "! <p class="shorttext synchronized">List of EntityControl</p>
      tyt_entity_control TYPE STANDARD TABLE OF tys_entity_control WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of SAP_MESSAGE</p>
      BEGIN OF tys_value_controls_1,
        "! TARGET
        target       TYPE /iwbep/v4_value_control,
        "! LONGTEXT_URL
        longtext_url TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_1.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Message</p>
      BEGIN OF tys_sap_message,
        "! <em>Value Control Structure</em>
        value_controls     TYPE tys_value_controls_1,
        "! code
        code               TYPE string,
        "! message
        message            TYPE string,
        "! target
        target             TYPE string,
        "! additionalTargets
        additional_targets TYPE STANDARD TABLE OF tys_types_for_prim_colls-additional_targets WITH DEFAULT KEY,
        "! transition
        transition         TYPE abap_bool,
        "! numericSeverity
        numeric_severity   TYPE int1,
        "! longtextUrl
        longtext_url       TYPE string,
      END OF tys_sap_message,
      "! <p class="shorttext synchronized">List of SAP__Message</p>
      tyt_sap_message TYPE STANDARD TABLE OF tys_sap_message WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of ZHIMS_C_ZBILL_HEAD_ITEMTYP</p>
      BEGIN OF tys_value_controls_2,
        "! ZLCLLASTCHANGED
        zlcllastchanged            TYPE /iwbep/v4_value_control,
        "! ZLASTCHANGED
        zlastchanged               TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_CREATION_DATE
        draft_entity_creation_date TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_LAST_CHANGE_D
        draft_entity_last_change_d TYPE /iwbep/v4_value_control,
        "! ENTITY_CONTROL
        entity_control             TYPE /iwbep/v4_value_control,
        "! FIELD_CONTROL
        field_control              TYPE /iwbep/v4_value_control,
        "! DRAFT_ADMINISTRATIVE_DATA
        draft_administrative_data  TYPE /iwbep/v4_value_control,
        "! SIBLING_ENTITY
        sibling_entity             TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_2.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of ZHIMS_C_ZIPD_FBILL_HDRTYPE</p>
      BEGIN OF tys_value_controls_3,
        "! ZDATE
        zdate                      TYPE /iwbep/v4_value_control,
        "! ZLCLLASTCHANGED
        zlcllastchanged            TYPE /iwbep/v4_value_control,
        "! ZLASTCHANGED
        zlastchanged               TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_CREATION_DATE
        draft_entity_creation_date TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_LAST_CHANGE_D
        draft_entity_last_change_d TYPE /iwbep/v4_value_control,
        "! CREATE_BY_ASSOCIATION_CONT
        create_by_association_cont TYPE /iwbep/v4_value_control,
        "! ENTITY_CONTROL
        entity_control             TYPE /iwbep/v4_value_control,
        "! FIELD_CONTROL
        field_control              TYPE /iwbep/v4_value_control,
        "! OPERATION_CONTROL
        operation_control          TYPE /iwbep/v4_value_control,
        "! DRAFT_ADMINISTRATIVE_DATA
        draft_administrative_data  TYPE /iwbep/v4_value_control,
        "! SIBLING_ENTITY
        sibling_entity             TYPE /iwbep/v4_value_control,
        "! BED
        bed                        TYPE /iwbep/v4_value_control,
        "! ZBILL_HEAD
        zbill_head                 TYPE /iwbep/v4_value_control,
        "! ZPACK_REQ
        zpack_req                  TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_3.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of ZHIMS_C_ZPACK_REQ_ITMTYPE</p>
      BEGIN OF tys_value_controls_4,
        "! ZLCLLASTCHANGED
        zlcllastchanged            TYPE /iwbep/v4_value_control,
        "! ZLASTCHANGED
        zlastchanged               TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_CREATION_DATE
        draft_entity_creation_date TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_LAST_CHANGE_D
        draft_entity_last_change_d TYPE /iwbep/v4_value_control,
        "! ENTITY_CONTROL
        entity_control             TYPE /iwbep/v4_value_control,
        "! DRAFT_ADMINISTRATIVE_DATA
        draft_administrative_data  TYPE /iwbep/v4_value_control,
        "! SIBLING_ENTITY
        sibling_entity             TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_4.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of I_DRAFT_ADMINISTRATIVE_D_2</p>
      BEGIN OF tys_value_controls_5,
        "! CREATION_DATE_TIME
        creation_date_time         TYPE /iwbep/v4_value_control,
        "! LAST_CHANGE_DATE_TIME
        last_change_date_time      TYPE /iwbep/v4_value_control,
        "! PROCESSING_START_DATE_TIME
        processing_start_date_time TYPE /iwbep/v4_value_control,
        "! ENQUEUE_START_DATE_TIME
        enqueue_start_date_time    TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_5.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of ZHIMS_C_ZIPD_FBILL_BED_ITY</p>
      BEGIN OF tys_value_controls_6,
        "! FROM_DT
        from_dt                    TYPE /iwbep/v4_value_control,
        "! TO_DT
        to_dt                      TYPE /iwbep/v4_value_control,
        "! ZLCLLASTCHANGED
        zlcllastchanged            TYPE /iwbep/v4_value_control,
        "! ZLASTCHANGED
        zlastchanged               TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_CREATION_DATE
        draft_entity_creation_date TYPE /iwbep/v4_value_control,
        "! DRAFT_ENTITY_LAST_CHANGE_D
        draft_entity_last_change_d TYPE /iwbep/v4_value_control,
        "! ENTITY_CONTROL
        entity_control             TYPE /iwbep/v4_value_control,
        "! DRAFT_ADMINISTRATIVE_DATA
        draft_administrative_data  TYPE /iwbep/v4_value_control,
        "! SIBLING_ENTITY
        sibling_entity             TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_6.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action Edit</p>
      "! <em>with the internal name</em> EDIT
      BEGIN OF tys_parameters_1,
        "! PreserveChanges
        preserve_changes TYPE abap_bool,
      END OF tys_parameters_1,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_1</p>
      tyt_parameters_1 TYPE STANDARD TABLE OF tys_parameters_1 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZBILL_HEAD_ITEMControl</p>
      BEGIN OF tys_zhims_c_zbill_head_itemcon,
        "! Amount
        amount        TYPE int1,
        "! BillHead
        bill_head     TYPE int1,
        "! BillSubhead
        bill_subhead  TYPE int1,
        "! Cuky
        cuky          TYPE int1,
        "! IpdPack
        ipd_pack      TYPE int1,
        "! Limit
        limit         TYPE int1,
        "! PackageLimit
        package_limit TYPE int1,
      END OF tys_zhims_c_zbill_head_itemcon,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZBILL_HEAD_ITEMControl</p>
      tyt_zhims_c_zbill_head_itemcon TYPE STANDARD TABLE OF tys_zhims_c_zbill_head_itemcon WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZIPD_FBILL_HDRCbAControl</p>
      BEGIN OF tys_zhims_c_zipd_fbill_hdrcb_a,
        "! _BED
        bed        TYPE abap_bool,
        "! _ZBILL_HEAD
        zbill_head TYPE abap_bool,
        "! _ZPACK_REQ
        zpack_req  TYPE abap_bool,
      END OF tys_zhims_c_zipd_fbill_hdrcb_a,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZIPD_FBILL_HDRCbAControl</p>
      tyt_zhims_c_zipd_fbill_hdrcb_a TYPE STANDARD TABLE OF tys_zhims_c_zipd_fbill_hdrcb_a WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZIPD_FBILL_HDRControl</p>
      BEGIN OF tys_zhims_c_zipd_fbill_hdrcont,
        "! Either
        either TYPE int1,
      END OF tys_zhims_c_zipd_fbill_hdrcont,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZIPD_FBILL_HDRControl</p>
      tyt_zhims_c_zipd_fbill_hdrcont TYPE STANDARD TABLE OF tys_zhims_c_zipd_fbill_hdrcont WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZIPD_FBILL_HDROperationControl</p>
      BEGIN OF tys_zhims_c_zipd_fbill_hdroper,
        "! Edit
        edit TYPE abap_bool,
      END OF tys_zhims_c_zipd_fbill_hdroper,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZIPD_FBILL_HDROperationControl</p>
      tyt_zhims_c_zipd_fbill_hdroper TYPE STANDARD TABLE OF tys_zhims_c_zipd_fbill_hdroper WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">I_DraftAdministrativeDataType</p>
      BEGIN OF tys_i_draft_administrative_d_2,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_5,
        "! <em>Key property</em> DraftUUID
        draft_uuid                 TYPE sysuuid_x16,
        "! <em>Key property</em> DraftEntityType
        draft_entity_type          TYPE c LENGTH 30,
        "! CreationDateTime
        creation_date_time         TYPE timestampl,
        "! CreatedByUser
        created_by_user            TYPE c LENGTH 12,
        "! LastChangeDateTime
        last_change_date_time      TYPE timestampl,
        "! LastChangedByUser
        last_changed_by_user       TYPE c LENGTH 12,
        "! DraftAccessType
        draft_access_type          TYPE c LENGTH 1,
        "! ProcessingStartDateTime
        processing_start_date_time TYPE timestampl,
        "! InProcessByUser
        in_process_by_user         TYPE c LENGTH 12,
        "! DraftIsKeptByUser
        draft_is_kept_by_user      TYPE abap_bool,
        "! EnqueueStartDateTime
        enqueue_start_date_time    TYPE timestampl,
        "! DraftIsCreatedByMe
        draft_is_created_by_me     TYPE abap_bool,
        "! DraftIsLastChangedByMe
        draft_is_last_changed_by_m TYPE abap_bool,
        "! DraftIsProcessedByMe
        draft_is_processed_by_me   TYPE abap_bool,
        "! CreatedByUserDescription
        created_by_user_descriptio TYPE c LENGTH 80,
        "! LastChangedByUserDescription
        last_changed_by_user_descr TYPE c LENGTH 80,
        "! InProcessByUserDescription
        in_process_by_user_descrip TYPE c LENGTH 80,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_i_draft_administrative_d_2,
      "! <p class="shorttext synchronized">List of I_DraftAdministrativeDataType</p>
      tyt_i_draft_administrative_d_2 TYPE STANDARD TABLE OF tys_i_draft_administrative_d_2 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZBILL_HEAD_ITEMType</p>
      BEGIN OF tys_zhims_c_zbill_head_itemtyp,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_2,
        "! <em>Key property</em> PatientId
        patient_id                 TYPE c LENGTH 10,
        "! <em>Key property</em> IpdBill
        ipd_bill                   TYPE c LENGTH 10,
        "! <em>Key property</em> ItmNo
        itm_no                     TYPE c LENGTH 20,
        "! IpdPack
        ipd_pack                   TYPE c LENGTH 25,
        "! BillHead
        bill_head                  TYPE c LENGTH 20,
        "! BillSubhead
        bill_subhead               TYPE c LENGTH 20,
        "! Amount
        amount                     TYPE decfloat16,
        "! PackageLimit
        package_limit              TYPE c LENGTH 10,
        "! Limit
        limit                      TYPE c LENGTH 10,
        "! DiscountPer
        discount_per               TYPE p LENGTH 3 DECIMALS 2,
        "! DiscountRs
        discount_rs                TYPE decfloat16,
        "! NetAmount
        net_amount                 TYPE decfloat16,
        "! Cuky
        cuky                       TYPE c LENGTH 5,
        "! ServiceCharge
        service_charge             TYPE c LENGTH 25,
        "! Zcreatedby
        zcreatedby                 TYPE c LENGTH 12,
        "! Zchngdby
        zchngdby                   TYPE c LENGTH 12,
        "! Zlcllastchanged
        zlcllastchanged            TYPE timestampl,
        "! Zlastchanged
        zlastchanged               TYPE timestampl,
        "! HasDraftEntity
        has_draft_entity           TYPE abap_bool,
        "! DraftEntityCreationDateTime
        draft_entity_creation_date TYPE timestampl,
        "! DraftEntityLastChangeDateTime
        draft_entity_last_change_d TYPE timestampl,
        "! HasActiveEntity
        has_active_entity          TYPE abap_bool,
        "! <em>Key property</em> IsActiveEntity
        is_active_entity           TYPE abap_bool,
        "! __EntityControl
        entity_control             TYPE tys_entity_control,
        "! __FieldControl
        field_control              TYPE tys_zhims_c_zbill_head_itemcon,
        "! SAP__Messages
        sap_messages               TYPE tyt_sap_message,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_zhims_c_zbill_head_itemtyp,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZBILL_HEAD_ITEMType</p>
      tyt_zhims_c_zbill_head_itemtyp TYPE STANDARD TABLE OF tys_zhims_c_zbill_head_itemtyp WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZIPD_FBILL_BED_IType</p>
      BEGIN OF tys_zhims_c_zipd_fbill_bed_ity,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_6,
        "! <em>Key property</em> PatientId
        patient_id                 TYPE c LENGTH 10,
        "! <em>Key property</em> IpdBill
        ipd_bill                   TYPE c LENGTH 10,
        "! <em>Key property</em> ItmNo
        itm_no                     TYPE c LENGTH 20,
        "! IpdPack
        ipd_pack                   TYPE c LENGTH 25,
        "! BedAssigned
        bed_assigned               TYPE c LENGTH 40,
        "! BedCharged
        bed_charged                TYPE c LENGTH 20,
        "! FromDt
        from_dt                    TYPE datn,
        "! ToDt
        to_dt                      TYPE datn,
        "! Quanty
        quanty                     TYPE p LENGTH 2 DECIMALS 2,
        "! Charge
        charge                     TYPE decfloat16,
        "! Amount
        amount                     TYPE decfloat16,
        "! Cuky
        cuky                       TYPE c LENGTH 5,
        "! Quan
        quan                       TYPE c LENGTH 3,
        "! Zcreatedby
        zcreatedby                 TYPE c LENGTH 12,
        "! Zchngdby
        zchngdby                   TYPE c LENGTH 12,
        "! Zlcllastchanged
        zlcllastchanged            TYPE timestampl,
        "! Zlastchanged
        zlastchanged               TYPE timestampl,
        "! HasDraftEntity
        has_draft_entity           TYPE abap_bool,
        "! DraftEntityCreationDateTime
        draft_entity_creation_date TYPE timestampl,
        "! DraftEntityLastChangeDateTime
        draft_entity_last_change_d TYPE timestampl,
        "! HasActiveEntity
        has_active_entity          TYPE abap_bool,
        "! <em>Key property</em> IsActiveEntity
        is_active_entity           TYPE abap_bool,
        "! __EntityControl
        entity_control             TYPE tys_entity_control,
        "! SAP__Messages
        sap_messages               TYPE tyt_sap_message,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_zhims_c_zipd_fbill_bed_ity,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZIPD_FBILL_BED_IType</p>
      tyt_zhims_c_zipd_fbill_bed_ity TYPE STANDARD TABLE OF tys_zhims_c_zipd_fbill_bed_ity WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZIPD_FBILL_HDRType</p>
      BEGIN OF tys_zhims_c_zipd_fbill_hdrtype,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_3,
        "! <em>Key property</em> PatientId
        patient_id                 TYPE c LENGTH 10,
        "! <em>Key property</em> IpdBill
        ipd_bill                   TYPE c LENGTH 10,
        "! Either
        either                     TYPE c LENGTH 15,
        "! AdmId
        adm_id                     TYPE c LENGTH 10,
        "! Zdate
        zdate                      TYPE datn,
        "! Ztime
        ztime                      TYPE timn,
        "! GrossAmount
        gross_amount               TYPE decfloat16,
        "! BefrGrossAmount
        befr_gross_amount          TYPE decfloat16,
        "! PackageAmount
        package_amount             TYPE decfloat16,
        "! ExcessAmount
        excess_amount              TYPE decfloat16,
        "! ServiceCharge
        service_charge             TYPE decfloat16,
        "! DiscPer
        disc_per                   TYPE p LENGTH 3 DECIMALS 2,
        "! ZdiscAmt
        zdisc_amt                  TYPE decfloat16,
        "! ZnetAmt
        znet_amt                   TYPE decfloat16,
        "! Amount
        amount                     TYPE decfloat16,
        "! AfterdNetAmount
        afterd_net_amount          TYPE decfloat16,
        "! AnnexGrossAmount
        annex_gross_amount         TYPE decfloat16,
        "! AnnexServiceCharge
        annex_service_charge       TYPE decfloat16,
        "! AnnexZnetAmt
        annex_znet_amt             TYPE decfloat16,
        "! InaddItems
        inadd_items                TYPE c LENGTH 30,
        "! NonSecAmt
        non_sec_amt                TYPE decfloat16,
        "! CoPaymentAmt
        co_payment_amt             TYPE decfloat16,
        "! GstinNo
        gstin_no                   TYPE c LENGTH 3,
        "! Approved
        approved                   TYPE c LENGTH 3,
        "! Cuky
        cuky                       TYPE c LENGTH 5,
        "! Zcreatedby
        zcreatedby                 TYPE c LENGTH 12,
        "! Zchngdby
        zchngdby                   TYPE c LENGTH 12,
        "! Zlcllastchanged
        zlcllastchanged            TYPE timestampl,
        "! Zlastchanged
        zlastchanged               TYPE timestampl,
        "! HasDraftEntity
        has_draft_entity           TYPE abap_bool,
        "! DraftEntityCreationDateTime
        draft_entity_creation_date TYPE timestampl,
        "! DraftEntityLastChangeDateTime
        draft_entity_last_change_d TYPE timestampl,
        "! HasActiveEntity
        has_active_entity          TYPE abap_bool,
        "! <em>Key property</em> IsActiveEntity
        is_active_entity           TYPE abap_bool,
        "! __CreateByAssociationControl
        create_by_association_cont TYPE tys_zhims_c_zipd_fbill_hdrcb_a,
        "! __EntityControl
        entity_control             TYPE tys_entity_control,
        "! __FieldControl
        field_control              TYPE tys_zhims_c_zipd_fbill_hdrcont,
        "! __OperationControl
        operation_control          TYPE tys_zhims_c_zipd_fbill_hdroper,
        "! SAP__Messages
        sap_messages               TYPE tyt_sap_message,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_zhims_c_zipd_fbill_hdrtype,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZIPD_FBILL_HDRType</p>
      tyt_zhims_c_zipd_fbill_hdrtype TYPE STANDARD TABLE OF tys_zhims_c_zipd_fbill_hdrtype WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_C_ZPACK_REQ_ITMType</p>
      BEGIN OF tys_zhims_c_zpack_req_itmtype,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_4,
        "! <em>Key property</em> PatientId
        patient_id                 TYPE c LENGTH 10,
        "! <em>Key property</em> IpdBill
        ipd_bill                   TYPE c LENGTH 10,
        "! <em>Key property</em> ItmNo
        itm_no                     TYPE c LENGTH 20,
        "! ServiceReq
        service_req                TYPE c LENGTH 25,
        "! Zcreatedby
        zcreatedby                 TYPE c LENGTH 12,
        "! Zchngdby
        zchngdby                   TYPE c LENGTH 12,
        "! Zlcllastchanged
        zlcllastchanged            TYPE timestampl,
        "! Zlastchanged
        zlastchanged               TYPE timestampl,
        "! HasDraftEntity
        has_draft_entity           TYPE abap_bool,
        "! DraftEntityCreationDateTime
        draft_entity_creation_date TYPE timestampl,
        "! DraftEntityLastChangeDateTime
        draft_entity_last_change_d TYPE timestampl,
        "! HasActiveEntity
        has_active_entity          TYPE abap_bool,
        "! <em>Key property</em> IsActiveEntity
        is_active_entity           TYPE abap_bool,
        "! __EntityControl
        entity_control             TYPE tys_entity_control,
        "! SAP__Messages
        sap_messages               TYPE tyt_sap_message,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_zhims_c_zpack_req_itmtype,
      "! <p class="shorttext synchronized">List of ZHIMS_C_ZPACK_REQ_ITMType</p>
      tyt_zhims_c_zpack_req_itmtype TYPE STANDARD TABLE OF tys_zhims_c_zpack_req_itmtype WITH DEFAULT KEY.


    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the entity sets</p>
      BEGIN OF gcs_entity_set,
        "! I_DraftAdministrativeData
        "! <br/> Collection of type 'I_DraftAdministrativeDataType'
        i_draft_administrative_dat TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'I_DRAFT_ADMINISTRATIVE_DAT',
        "! ZHIMS_C_ZBILL_HEAD_ITEM
        "! <br/> Collection of type 'ZHIMS_C_ZBILL_HEAD_ITEMType'
        zhims_c_zbill_head_item    TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ZHIMS_C_ZBILL_HEAD_ITEM',
        "! ZHIMS_C_ZIPD_FBILL_BED_I
        "! <br/> Collection of type 'ZHIMS_C_ZIPD_FBILL_BED_IType'
        zhims_c_zipd_fbill_bed_i   TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ZHIMS_C_ZIPD_FBILL_BED_I',
        "! ZHIMS_C_ZIPD_FBILL_HDR
        "! <br/> Collection of type 'ZHIMS_C_ZIPD_FBILL_HDRType'
        zhims_c_zipd_fbill_hdr     TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ZHIMS_C_ZIPD_FBILL_HDR',
        "! ZHIMS_C_ZPACK_REQ_ITM
        "! <br/> Collection of type 'ZHIMS_C_ZPACK_REQ_ITMType'
        zhims_c_zpack_req_itm      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ZHIMS_C_ZPACK_REQ_ITM',
      END OF gcs_entity_set .

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the bound actions</p>
      BEGIN OF gcs_bound_action,
        "! Activate
        "! <em>bound against entity type</em> ZHIMS_C_ZIPD_FBILL_HDRType
        activate TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ACTIVATE',
        "! Discard
        "! <em>bound against entity type</em> ZHIMS_C_ZIPD_FBILL_HDRType
        discard  TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DISCARD',
        "! Edit
        "! <em>bound against entity type</em> ZHIMS_C_ZIPD_FBILL_HDRType
        "! <br/> See structure type {@link ..tys_parameters_1} for the parameters
        edit     TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'EDIT',
        "! Prepare
        "! <em>bound against entity type</em> ZHIMS_C_ZIPD_FBILL_HDRType
        prepare  TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'PREPARE',
        "! Resume
        "! <em>bound against entity type</em> ZHIMS_C_ZIPD_FBILL_HDRType
        resume   TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'RESUME',
      END OF gcs_bound_action.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for complex types</p>
      BEGIN OF gcs_complex_type,
        "! <p class="shorttext synchronized">Internal names for EntityControl</p>
        "! See also structure type {@link ..tys_entity_control}
        BEGIN OF entity_control,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF entity_control,
        "! <p class="shorttext synchronized">Internal names for SAP__Message</p>
        "! See also structure type {@link ..tys_sap_message}
        BEGIN OF sap_message,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_message,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZBILL_HEAD_ITEMControl</p>
        "! See also structure type {@link ..tys_zhims_c_zbill_head_itemcon}
        BEGIN OF zhims_c_zbill_head_itemcon,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF zhims_c_zbill_head_itemcon,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZIPD_FBILL_HDRCbAControl</p>
        "! See also structure type {@link ..tys_zhims_c_zipd_fbill_hdrcb_a}
        BEGIN OF zhims_c_zipd_fbill_hdrcb_a,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF zhims_c_zipd_fbill_hdrcb_a,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZIPD_FBILL_HDRControl</p>
        "! See also structure type {@link ..tys_zhims_c_zipd_fbill_hdrcont}
        BEGIN OF zhims_c_zipd_fbill_hdrcont,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF zhims_c_zipd_fbill_hdrcont,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZIPD_FBILL_HDROperationControl</p>
        "! See also structure type {@link ..tys_zhims_c_zipd_fbill_hdroper}
        BEGIN OF zhims_c_zipd_fbill_hdroper,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF zhims_c_zipd_fbill_hdroper,
      END OF gcs_complex_type.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for entity types</p>
      BEGIN OF gcs_entity_type,
        "! <p class="shorttext synchronized">Internal names for I_DraftAdministrativeDataType</p>
        "! See also structure type {@link ..tys_i_draft_administrative_d_2}
        BEGIN OF i_draft_administrative_d_2,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF i_draft_administrative_d_2,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZBILL_HEAD_ITEMType</p>
        "! See also structure type {@link ..tys_zhims_c_zbill_head_itemtyp}
        BEGIN OF zhims_c_zbill_head_itemtyp,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! DraftAdministrativeData
            draft_administrative_data TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DRAFT_ADMINISTRATIVE_DATA',
            "! _FBILL_HDR
            fbill_hdr                 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'FBILL_HDR',
            "! SiblingEntity
            sibling_entity            TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'SIBLING_ENTITY',
          END OF navigation,
        END OF zhims_c_zbill_head_itemtyp,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZIPD_FBILL_BED_IType</p>
        "! See also structure type {@link ..tys_zhims_c_zipd_fbill_bed_ity}
        BEGIN OF zhims_c_zipd_fbill_bed_ity,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! DraftAdministrativeData
            draft_administrative_data TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DRAFT_ADMINISTRATIVE_DATA',
            "! _FBILL_HDR
            fbill_hdr                 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'FBILL_HDR',
            "! SiblingEntity
            sibling_entity            TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'SIBLING_ENTITY',
          END OF navigation,
        END OF zhims_c_zipd_fbill_bed_ity,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZIPD_FBILL_HDRType</p>
        "! See also structure type {@link ..tys_zhims_c_zipd_fbill_hdrtype}
        BEGIN OF zhims_c_zipd_fbill_hdrtype,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! _BED
            bed                       TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'BED',
            "! DraftAdministrativeData
            draft_administrative_data TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DRAFT_ADMINISTRATIVE_DATA',
            "! SiblingEntity
            sibling_entity            TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'SIBLING_ENTITY',
            "! _ZBILL_HEAD
            zbill_head                TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ZBILL_HEAD',
            "! _ZPACK_REQ
            zpack_req                 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ZPACK_REQ',
          END OF navigation,
        END OF zhims_c_zipd_fbill_hdrtype,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_C_ZPACK_REQ_ITMType</p>
        "! See also structure type {@link ..tys_zhims_c_zpack_req_itmtype}
        BEGIN OF zhims_c_zpack_req_itmtype,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! DraftAdministrativeData
            draft_administrative_data TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DRAFT_ADMINISTRATIVE_DATA',
            "! _FBILL_HDR
            fbill_hdr                 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'FBILL_HDR',
            "! SiblingEntity
            sibling_entity            TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'SIBLING_ENTITY',
          END OF navigation,
        END OF zhims_c_zpack_req_itmtype,
      END OF gcs_entity_type.


    METHODS /iwbep/if_v4_mp_basic_pm~define REDEFINITION.


  PRIVATE SECTION.

    "! <p class="shorttext synchronized">Model</p>
    DATA mo_model TYPE REF TO /iwbep/if_v4_pm_model.


    "! <p class="shorttext synchronized">Define EntityControl</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_entity_control RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Message</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_message RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZBILL_HEAD_ITEMControl</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zbill_head_itemcon RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZIPD_FBILL_HDRCbAControl</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zipd_fbill_hdrcb_a RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZIPD_FBILL_HDRControl</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zipd_fbill_hdrcont RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZIPD_FBILL_HDROperationControl</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zipd_fbill_hdroper RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define I_DraftAdministrativeDataType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_i_draft_administrative_d_2 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZBILL_HEAD_ITEMType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zbill_head_itemtyp RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZIPD_FBILL_BED_IType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zipd_fbill_bed_ity RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZIPD_FBILL_HDRType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zipd_fbill_hdrtype RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ZHIMS_C_ZPACK_REQ_ITMType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_c_zpack_req_itmtype RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define Activate</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_activate RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define Discard</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_discard RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define Edit</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_edit RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define Prepare</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_prepare RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define Resume</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_resume RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define all primitive types</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS define_primitive_types RAISING /iwbep/cx_gateway.

ENDCLASS.



CLASS ZPBILL_SCOM_API_V4 IMPLEMENTATION.


  METHOD /iwbep/if_v4_mp_basic_pm~define.

    mo_model = io_model.
    mo_model->set_schema_namespace( 'com.sap.gateway.srvd.zhims_c_zipd_fbill_hdr_sd.v0001' ) ##NO_TEXT.

    def_entity_control( ).
    def_sap_message( ).
    def_zhims_c_zbill_head_itemcon( ).
    def_zhims_c_zipd_fbill_hdrcb_a( ).
    def_zhims_c_zipd_fbill_hdrcont( ).
    def_zhims_c_zipd_fbill_hdroper( ).
    def_i_draft_administrative_d_2( ).
    def_zhims_c_zbill_head_itemtyp( ).
    def_zhims_c_zipd_fbill_bed_ity( ).
    def_zhims_c_zipd_fbill_hdrtype( ).
    def_zhims_c_zpack_req_itmtype( ).
    def_activate( ).
    def_discard( ).
    def_edit( ).
    def_prepare( ).
    def_resume( ).
    define_primitive_types( ).

  ENDMETHOD.


  METHOD define_primitive_types.

    DATA lo_primitive_type TYPE REF TO /iwbep/if_v4_pm_prim_type.


    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'PRESERVE_CHANGES'
                            iv_element             = VALUE tys_types_for_prim_types-preserve_changes( ) ).
    lo_primitive_type->set_edm_type( 'Boolean' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_activate.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'ACTIVATE' ).
    lo_action->set_edm_name( 'Activate' ) ##NO_TEXT.


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_return = lo_action->create_return( ).
    lo_return->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).

  ENDMETHOD.


  METHOD def_discard.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DISCARD' ).
    lo_action->set_edm_name( 'Discard' ) ##NO_TEXT.


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_parameter->set_is_binding_parameter( ).

  ENDMETHOD.


  METHOD def_edit.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'EDIT' ).
    lo_action->set_edm_name( 'Edit' ) ##NO_TEXT.


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'PRESERVE_CHANGES' ).
    lo_parameter->set_edm_name( 'PreserveChanges' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'PRESERVE_CHANGES' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).

  ENDMETHOD.


  METHOD def_entity_control.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'ENTITY_CONTROL'
                                    is_structure              = VALUE tys_entity_control( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'EntityControl' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'DELETABLE' ).
    lo_primitive_property->set_edm_name( 'Deletable' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'UPDATABLE' ).
    lo_primitive_property->set_edm_name( 'Updatable' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_i_draft_administrative_d_2.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'I_DRAFT_ADMINISTRATIVE_D_2'
                                    is_structure              = VALUE tys_i_draft_administrative_d_2( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'I_DraftAdministrativeDataType' ) ##NO_TEXT.
    lo_entity_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_entity_set = lo_entity_type->create_entity_set( 'I_DRAFT_ADMINISTRATIVE_DAT' ).
    lo_entity_set->set_edm_name( 'I_DraftAdministrativeData' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_UUID' ).
    lo_primitive_property->set_edm_name( 'DraftUUID' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_TYPE' ).
    lo_primitive_property->set_edm_name( 'DraftEntityType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 30 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATION_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'CreationDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATED_BY_USER' ).
    lo_primitive_property->set_edm_name( 'CreatedByUser' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LAST_CHANGE_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'LastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LAST_CHANGED_BY_USER' ).
    lo_primitive_property->set_edm_name( 'LastChangedByUser' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ACCESS_TYPE' ).
    lo_primitive_property->set_edm_name( 'DraftAccessType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PROCESSING_START_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'ProcessingStartDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IN_PROCESS_BY_USER' ).
    lo_primitive_property->set_edm_name( 'InProcessByUser' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_IS_KEPT_BY_USER' ).
    lo_primitive_property->set_edm_name( 'DraftIsKeptByUser' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ENQUEUE_START_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'EnqueueStartDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_IS_CREATED_BY_ME' ).
    lo_primitive_property->set_edm_name( 'DraftIsCreatedByMe' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_IS_LAST_CHANGED_BY_M' ).
    lo_primitive_property->set_edm_name( 'DraftIsLastChangedByMe' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_IS_PROCESSED_BY_ME' ).
    lo_primitive_property->set_edm_name( 'DraftIsProcessedByMe' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATED_BY_USER_DESCRIPTIO' ).
    lo_primitive_property->set_edm_name( 'CreatedByUserDescription' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LAST_CHANGED_BY_USER_DESCR' ).
    lo_primitive_property->set_edm_name( 'LastChangedByUserDescription' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IN_PROCESS_BY_USER_DESCRIP' ).
    lo_primitive_property->set_edm_name( 'InProcessByUserDescription' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_prepare.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'PREPARE' ).
    lo_action->set_edm_name( 'Prepare' ) ##NO_TEXT.


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_parameter->set_is_binding_parameter( ).

  ENDMETHOD.


  METHOD def_resume.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'RESUME' ).
    lo_action->set_edm_name( 'Resume' ) ##NO_TEXT.


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_parameter->set_is_binding_parameter( ).

  ENDMETHOD.


  METHOD def_sap_message.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'SAP_MESSAGE'
                                    is_structure              = VALUE tys_sap_message( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'SAP__Message' ) ##NO_TEXT.
    lo_complex_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_primitive_property = lo_complex_type->get_primitive_property( 'CODE' ).
    lo_primitive_property->set_edm_name( 'code' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'MESSAGE' ).
    lo_primitive_property->set_edm_name( 'message' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'TARGET' ).
    lo_primitive_property->set_edm_name( 'target' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_complex_type->get_primitive_property( 'ADDITIONAL_TARGETS' ).
    lo_primitive_property->set_edm_name( 'additionalTargets' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_collection( ).

    lo_primitive_property = lo_complex_type->get_primitive_property( 'TRANSITION' ).
    lo_primitive_property->set_edm_name( 'transition' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'NUMERIC_SEVERITY' ).
    lo_primitive_property->set_edm_name( 'numericSeverity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'LONGTEXT_URL' ).
    lo_primitive_property->set_edm_name( 'longtextUrl' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_zhims_c_zbill_head_itemcon.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'ZHIMS_C_ZBILL_HEAD_ITEMCON'
                                    is_structure              = VALUE tys_zhims_c_zbill_head_itemcon( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'ZHIMS_C_ZBILL_HEAD_ITEMControl' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'AMOUNT' ).
    lo_primitive_property->set_edm_name( 'Amount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BILL_HEAD' ).
    lo_primitive_property->set_edm_name( 'BillHead' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BILL_SUBHEAD' ).
    lo_primitive_property->set_edm_name( 'BillSubhead' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'CUKY' ).
    lo_primitive_property->set_edm_name( 'Cuky' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'IPD_PACK' ).
    lo_primitive_property->set_edm_name( 'IpdPack' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'LIMIT' ).
    lo_primitive_property->set_edm_name( 'Limit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PACKAGE_LIMIT' ).
    lo_primitive_property->set_edm_name( 'PackageLimit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_zhims_c_zbill_head_itemtyp.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ZHIMS_C_ZBILL_HEAD_ITEMTYP'
                                    is_structure              = VALUE tys_zhims_c_zbill_head_itemtyp( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ZHIMS_C_ZBILL_HEAD_ITEMType' ) ##NO_TEXT.
    lo_entity_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_entity_set = lo_entity_type->create_entity_set( 'ZHIMS_C_ZBILL_HEAD_ITEM' ).
    lo_entity_set->set_edm_name( 'ZHIMS_C_ZBILL_HEAD_ITEM' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PATIENT_ID' ).
    lo_primitive_property->set_edm_name( 'PatientId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_BILL' ).
    lo_primitive_property->set_edm_name( 'IpdBill' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITM_NO' ).
    lo_primitive_property->set_edm_name( 'ItmNo' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_PACK' ).
    lo_primitive_property->set_edm_name( 'IpdPack' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 25 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BILL_HEAD' ).
    lo_primitive_property->set_edm_name( 'BillHead' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BILL_SUBHEAD' ).
    lo_primitive_property->set_edm_name( 'BillSubhead' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'AMOUNT' ).
    lo_primitive_property->set_edm_name( 'Amount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PACKAGE_LIMIT' ).
    lo_primitive_property->set_edm_name( 'PackageLimit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LIMIT' ).
    lo_primitive_property->set_edm_name( 'Limit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DISCOUNT_PER' ).
    lo_primitive_property->set_edm_name( 'DiscountPer' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 5 ) ##NUMBER_OK.
    lo_primitive_property->set_scale( 2 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DISCOUNT_RS' ).
    lo_primitive_property->set_edm_name( 'DiscountRs' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NET_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'NetAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CUKY' ).
    lo_primitive_property->set_edm_name( 'Cuky' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 5 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SERVICE_CHARGE' ).
    lo_primitive_property->set_edm_name( 'ServiceCharge' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 25 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCREATEDBY' ).
    lo_primitive_property->set_edm_name( 'Zcreatedby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCHNGDBY' ).
    lo_primitive_property->set_edm_name( 'Zchngdby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLCLLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlcllastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_DRAFT_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasDraftEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_CREATION_DATE' ).
    lo_primitive_property->set_edm_name( 'DraftEntityCreationDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_LAST_CHANGE_D' ).
    lo_primitive_property->set_edm_name( 'DraftEntityLastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'IsActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'ENTITY_CONTROL' ).
    lo_complex_property->set_edm_name( '__EntityControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ENTITY_CONTROL' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'FIELD_CONTROL' ).
    lo_complex_property->set_edm_name( '__FieldControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ZHIMS_C_ZBILL_HEAD_ITEMCON' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'DRAFT_ADMINISTRATIVE_DATA' ).
    lo_navigation_property->set_edm_name( 'DraftAdministrativeData' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'I_DRAFT_ADMINISTRATIVE_D_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'FBILL_HDR' ).
    lo_navigation_property->set_edm_name( '_FBILL_HDR' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'SIBLING_ENTITY' ).
    lo_navigation_property->set_edm_name( 'SiblingEntity' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZBILL_HEAD_ITEMTYP' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_zhims_c_zipd_fbill_bed_ity.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ZHIMS_C_ZIPD_FBILL_BED_ITY'
                                    is_structure              = VALUE tys_zhims_c_zipd_fbill_bed_ity( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_BED_IType' ) ##NO_TEXT.
    lo_entity_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_entity_set = lo_entity_type->create_entity_set( 'ZHIMS_C_ZIPD_FBILL_BED_I' ).
    lo_entity_set->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_BED_I' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PATIENT_ID' ).
    lo_primitive_property->set_edm_name( 'PatientId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_BILL' ).
    lo_primitive_property->set_edm_name( 'IpdBill' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITM_NO' ).
    lo_primitive_property->set_edm_name( 'ItmNo' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_PACK' ).
    lo_primitive_property->set_edm_name( 'IpdPack' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 25 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BED_ASSIGNED' ).
    lo_primitive_property->set_edm_name( 'BedAssigned' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BED_CHARGED' ).
    lo_primitive_property->set_edm_name( 'BedCharged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FROM_DT' ).
    lo_primitive_property->set_edm_name( 'FromDt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Date' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'TO_DT' ).
    lo_primitive_property->set_edm_name( 'ToDt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Date' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUANTY' ).
    lo_primitive_property->set_edm_name( 'Quanty' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 3 ) ##NUMBER_OK.
    lo_primitive_property->set_scale( 2 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CHARGE' ).
    lo_primitive_property->set_edm_name( 'Charge' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 11 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'AMOUNT' ).
    lo_primitive_property->set_edm_name( 'Amount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CUKY' ).
    lo_primitive_property->set_edm_name( 'Cuky' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 5 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUAN' ).
    lo_primitive_property->set_edm_name( 'Quan' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCREATEDBY' ).
    lo_primitive_property->set_edm_name( 'Zcreatedby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCHNGDBY' ).
    lo_primitive_property->set_edm_name( 'Zchngdby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLCLLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlcllastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_DRAFT_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasDraftEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_CREATION_DATE' ).
    lo_primitive_property->set_edm_name( 'DraftEntityCreationDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_LAST_CHANGE_D' ).
    lo_primitive_property->set_edm_name( 'DraftEntityLastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'IsActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'ENTITY_CONTROL' ).
    lo_complex_property->set_edm_name( '__EntityControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ENTITY_CONTROL' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'DRAFT_ADMINISTRATIVE_DATA' ).
    lo_navigation_property->set_edm_name( 'DraftAdministrativeData' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'I_DRAFT_ADMINISTRATIVE_D_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'FBILL_HDR' ).
    lo_navigation_property->set_edm_name( '_FBILL_HDR' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'SIBLING_ENTITY' ).
    lo_navigation_property->set_edm_name( 'SiblingEntity' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_BED_ITY' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_zhims_c_zipd_fbill_hdrcb_a.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'ZHIMS_C_ZIPD_FBILL_HDRCB_A'
                                    is_structure              = VALUE tys_zhims_c_zipd_fbill_hdrcb_a( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_HDRCbAControl' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'BED' ).
    lo_primitive_property->set_edm_name( '_BED' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'ZBILL_HEAD' ).
    lo_primitive_property->set_edm_name( '_ZBILL_HEAD' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'ZPACK_REQ' ).
    lo_primitive_property->set_edm_name( '_ZPACK_REQ' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_zhims_c_zipd_fbill_hdrcont.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'ZHIMS_C_ZIPD_FBILL_HDRCONT'
                                    is_structure              = VALUE tys_zhims_c_zipd_fbill_hdrcont( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_HDRControl' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'EITHER' ).
    lo_primitive_property->set_edm_name( 'Either' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_zhims_c_zipd_fbill_hdroper.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'ZHIMS_C_ZIPD_FBILL_HDROPER'
                                    is_structure              = VALUE tys_zhims_c_zipd_fbill_hdroper( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_HDROperationControl' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'EDIT' ).
    lo_primitive_property->set_edm_name( 'Edit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_zhims_c_zipd_fbill_hdrtype.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ZHIMS_C_ZIPD_FBILL_HDRTYPE'
                                    is_structure              = VALUE tys_zhims_c_zipd_fbill_hdrtype( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_HDRType' ) ##NO_TEXT.
    lo_entity_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_entity_set = lo_entity_type->create_entity_set( 'ZHIMS_C_ZIPD_FBILL_HDR' ).
    lo_entity_set->set_edm_name( 'ZHIMS_C_ZIPD_FBILL_HDR' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PATIENT_ID' ).
    lo_primitive_property->set_edm_name( 'PatientId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_BILL' ).
    lo_primitive_property->set_edm_name( 'IpdBill' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'EITHER' ).
    lo_primitive_property->set_edm_name( 'Either' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 15 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ADM_ID' ).
    lo_primitive_property->set_edm_name( 'AdmId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZDATE' ).
    lo_primitive_property->set_edm_name( 'Zdate' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Date' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZTIME' ).
    lo_primitive_property->set_edm_name( 'Ztime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'TimeOfDay' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'GROSS_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'GrossAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BEFR_GROSS_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'BefrGrossAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PACKAGE_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'PackageAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'EXCESS_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'ExcessAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SERVICE_CHARGE' ).
    lo_primitive_property->set_edm_name( 'ServiceCharge' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DISC_PER' ).
    lo_primitive_property->set_edm_name( 'DiscPer' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 5 ) ##NUMBER_OK.
    lo_primitive_property->set_scale( 2 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZDISC_AMT' ).
    lo_primitive_property->set_edm_name( 'ZdiscAmt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZNET_AMT' ).
    lo_primitive_property->set_edm_name( 'ZnetAmt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'AMOUNT' ).
    lo_primitive_property->set_edm_name( 'Amount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'AFTERD_NET_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'AfterdNetAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ANNEX_GROSS_AMOUNT' ).
    lo_primitive_property->set_edm_name( 'AnnexGrossAmount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ANNEX_SERVICE_CHARGE' ).
    lo_primitive_property->set_edm_name( 'AnnexServiceCharge' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 13 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ANNEX_ZNET_AMT' ).
    lo_primitive_property->set_edm_name( 'AnnexZnetAmt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'INADD_ITEMS' ).
    lo_primitive_property->set_edm_name( 'InaddItems' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 30 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NON_SEC_AMT' ).
    lo_primitive_property->set_edm_name( 'NonSecAmt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CO_PAYMENT_AMT' ).
    lo_primitive_property->set_edm_name( 'CoPaymentAmt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_scale_variable( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'GSTIN_NO' ).
    lo_primitive_property->set_edm_name( 'GstinNo' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'APPROVED' ).
    lo_primitive_property->set_edm_name( 'Approved' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CUKY' ).
    lo_primitive_property->set_edm_name( 'Cuky' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 5 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCREATEDBY' ).
    lo_primitive_property->set_edm_name( 'Zcreatedby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCHNGDBY' ).
    lo_primitive_property->set_edm_name( 'Zchngdby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLCLLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlcllastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_DRAFT_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasDraftEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_CREATION_DATE' ).
    lo_primitive_property->set_edm_name( 'DraftEntityCreationDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_LAST_CHANGE_D' ).
    lo_primitive_property->set_edm_name( 'DraftEntityLastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'IsActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'CREATE_BY_ASSOCIATION_CONT' ).
    lo_complex_property->set_edm_name( '__CreateByAssociationControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ZHIMS_C_ZIPD_FBILL_HDRCB_A' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'ENTITY_CONTROL' ).
    lo_complex_property->set_edm_name( '__EntityControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ENTITY_CONTROL' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'FIELD_CONTROL' ).
    lo_complex_property->set_edm_name( '__FieldControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ZHIMS_C_ZIPD_FBILL_HDRCONT' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'OPERATION_CONTROL' ).
    lo_complex_property->set_edm_name( '__OperationControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ZHIMS_C_ZIPD_FBILL_HDROPER' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'BED' ).
    lo_navigation_property->set_edm_name( '_BED' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_BED_ITY' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'DRAFT_ADMINISTRATIVE_DATA' ).
    lo_navigation_property->set_edm_name( 'DraftAdministrativeData' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'I_DRAFT_ADMINISTRATIVE_D_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'SIBLING_ENTITY' ).
    lo_navigation_property->set_edm_name( 'SiblingEntity' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'ZBILL_HEAD' ).
    lo_navigation_property->set_edm_name( '_ZBILL_HEAD' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZBILL_HEAD_ITEMTYP' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'ZPACK_REQ' ).
    lo_navigation_property->set_edm_name( '_ZPACK_REQ' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZPACK_REQ_ITMTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).
    lo_navigation_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_zhims_c_zpack_req_itmtype.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ZHIMS_C_ZPACK_REQ_ITMTYPE'
                                    is_structure              = VALUE tys_zhims_c_zpack_req_itmtype( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ZHIMS_C_ZPACK_REQ_ITMType' ) ##NO_TEXT.
    lo_entity_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_entity_set = lo_entity_type->create_entity_set( 'ZHIMS_C_ZPACK_REQ_ITM' ).
    lo_entity_set->set_edm_name( 'ZHIMS_C_ZPACK_REQ_ITM' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PATIENT_ID' ).
    lo_primitive_property->set_edm_name( 'PatientId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IPD_BILL' ).
    lo_primitive_property->set_edm_name( 'IpdBill' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITM_NO' ).
    lo_primitive_property->set_edm_name( 'ItmNo' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SERVICE_REQ' ).
    lo_primitive_property->set_edm_name( 'ServiceReq' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 25 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCREATEDBY' ).
    lo_primitive_property->set_edm_name( 'Zcreatedby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZCHNGDBY' ).
    lo_primitive_property->set_edm_name( 'Zchngdby' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLCLLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlcllastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ZLASTCHANGED' ).
    lo_primitive_property->set_edm_name( 'Zlastchanged' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_DRAFT_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasDraftEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_CREATION_DATE' ).
    lo_primitive_property->set_edm_name( 'DraftEntityCreationDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRAFT_ENTITY_LAST_CHANGE_D' ).
    lo_primitive_property->set_edm_name( 'DraftEntityLastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 7 ) ##NUMBER_OK.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HAS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'HasActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IS_ACTIVE_ENTITY' ).
    lo_primitive_property->set_edm_name( 'IsActiveEntity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'ENTITY_CONTROL' ).
    lo_complex_property->set_edm_name( '__EntityControl' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'ENTITY_CONTROL' ).
    lo_complex_property->create_vcs_value_control( ).
    lo_complex_property->set_is_nullable( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'DRAFT_ADMINISTRATIVE_DATA' ).
    lo_navigation_property->set_edm_name( 'DraftAdministrativeData' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'I_DRAFT_ADMINISTRATIVE_D_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'FBILL_HDR' ).
    lo_navigation_property->set_edm_name( '_FBILL_HDR' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZIPD_FBILL_HDRTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'SIBLING_ENTITY' ).
    lo_navigation_property->set_edm_name( 'SiblingEntity' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'ZHIMS_C_ZPACK_REQ_ITMTYPE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one_optional ).
    lo_navigation_property->create_vcs_value_control( ).

  ENDMETHOD.
ENDCLASS.
