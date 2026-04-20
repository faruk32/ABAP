"! <p class="shorttext synchronized">Consumption model for client proxy - generated</p>
"! This class has been generated based on the metadata with namespace
"! <em>APS_OM_PRINT_QUEUE_SRV</em>
CLASS zopd_print_queue_scom DEFINITION
  PUBLIC
  INHERITING FROM /iwbep/cl_v4_abs_pm_model_prov
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      "! <p class="shorttext synchronized">Types for "OData Primitive Types"</p>
      BEGIN OF tys_types_for_prim_types,
        "! Used for primitive type ITEM_ID
        item_id           TYPE c LENGTH 32,
        "! Used for primitive type ITEM_ID_2
        item_id_2         TYPE c LENGTH 32,
        "! Used for primitive type QUEUE_NAME
        queue_name        TYPE c LENGTH 32,
        "! Used for primitive type QUEUE_NAME_2
        queue_name_2      TYPE c LENGTH 32,
        "! Used for primitive type QUEUE_NAME_3
        queue_name_3      TYPE c LENGTH 32,
        "! Used for primitive type QUEUE_NAME_4
        queue_name_4      TYPE c LENGTH 32,
        "! Used for primitive type TARGET_QUEUE_NAME
        target_queue_name TYPE c LENGTH 32,
        "! Used for primitive type TARGET_STATUS
        target_status     TYPE c LENGTH 1,
      END OF tys_types_for_prim_types.

    TYPES:
      "! <p class="shorttext synchronized">SAP__FitToPage</p>
      BEGIN OF tys_sap_fit_to_page,
        "! ErrorRecoveryBehavior
        error_recovery_behavior TYPE c LENGTH 8,
        "! IsEnabled
        is_enabled              TYPE abap_bool,
        "! MinimumFontSize
        minimum_font_size       TYPE int4,
      END OF tys_sap_fit_to_page,
      "! <p class="shorttext synchronized">List of SAP__FitToPage</p>
      tyt_sap_fit_to_page TYPE STANDARD TABLE OF tys_sap_fit_to_page WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__HeaderFooterField</p>
      BEGIN OF tys_sap_header_footer_field,
        "! Type
        type TYPE c LENGTH 256,
      END OF tys_sap_header_footer_field,
      "! <p class="shorttext synchronized">List of SAP__HeaderFooterField</p>
      tyt_sap_header_footer_field TYPE STANDARD TABLE OF tys_sap_header_footer_field WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__TableColumnFormat</p>
      BEGIN OF tys_sap_table_column_format,
        "! DisplayFormat
        display_format        TYPE c LENGTH 40,
        "! IANATimezone
        ianatimezone          TYPE string,
        "! IANATimezoneProperty
        ianatimezone_property TYPE string,
      END OF tys_sap_table_column_format,
      "! <p class="shorttext synchronized">List of SAP__TableColumnFormat</p>
      tyt_sap_table_column_format TYPE STANDARD TABLE OF tys_sap_table_column_format WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of function ChangeItemQueueAssignment</p>
      "! <em>with the internal name</em> CHANGE_ITEM_QUEUE_ASSIGNME
      BEGIN OF tys_parameters_1,
        "! ItemId
        item_id           TYPE c LENGTH 32,
        "! TargetQueueName
        target_queue_name TYPE c LENGTH 32,
      END OF tys_parameters_1,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_1</p>
      tyt_parameters_1 TYPE STANDARD TABLE OF tys_parameters_1 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of function ChangeItemStatus</p>
      "! <em>with the internal name</em> CHANGE_ITEM_STATUS
      BEGIN OF tys_parameters_2,
        "! QueueName
        queue_name    TYPE c LENGTH 32,
        "! ItemId
        item_id       TYPE c LENGTH 32,
        "! TargetStatus
        target_status TYPE c LENGTH 1,
      END OF tys_parameters_2,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_2</p>
      tyt_parameters_2 TYPE STANDARD TABLE OF tys_parameters_2 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of function CreateTestItem</p>
      "! <em>with the internal name</em> CREATE_TEST_ITEM
      BEGIN OF tys_parameters_3,
        "! QueueName
        queue_name TYPE c LENGTH 32,
      END OF tys_parameters_3,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_3</p>
      tyt_parameters_3 TYPE STANDARD TABLE OF tys_parameters_3 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of function ResumeQueue</p>
      "! <em>with the internal name</em> RESUME_QUEUE
      BEGIN OF tys_parameters_4,
        "! QueueName
        queue_name TYPE c LENGTH 32,
      END OF tys_parameters_4,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_4</p>
      tyt_parameters_4 TYPE STANDARD TABLE OF tys_parameters_4 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of function SetQueueOnHold</p>
      "! <em>with the internal name</em> SET_QUEUE_ON_HOLD
      BEGIN OF tys_parameters_5,
        "! QueueName
        queue_name TYPE c LENGTH 32,
      END OF tys_parameters_5,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_5</p>
      tyt_parameters_5 TYPE STANDARD TABLE OF tys_parameters_5 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ItemDocumentDownload</p>
      BEGIN OF tys_item_document_download,
        "! <em>Key property</em> ItemId
        item_id         TYPE c LENGTH 32,
        "! <em>Key property</em> CountId
        count_id        TYPE int1,
        "! DownloadBinary
        download_binary TYPE xstring,
        "! MimeType
        mime_type       TYPE c LENGTH 100,
      END OF tys_item_document_download,
      "! <p class="shorttext synchronized">List of ItemDocumentDownload</p>
      tyt_item_document_download TYPE STANDARD TABLE OF tys_item_document_download WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ItemDownload</p>
      BEGIN OF tys_item_download,
        "! <em>Key property</em> ItemId
        item_id         TYPE c LENGTH 32,
        "! DownloadBinary
        download_binary TYPE xstring,
        "! MimeType
        mime_type       TYPE c LENGTH 100,
      END OF tys_item_download,
      "! <p class="shorttext synchronized">List of ItemDownload</p>
      tyt_item_download TYPE STANDARD TABLE OF tys_item_download WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintClientUser</p>
      BEGIN OF tys_print_client_user,
        "! <em>Key property</em> Id
        id                  TYPE c LENGTH 12,
        "! Name
        name                TYPE c LENGTH 40,
        "! Description
        description         TYPE c LENGTH 80,
        "! IsLockedIndicator
        is_locked_indicator TYPE abap_bool,
        "! NewPassword
        new_password        TYPE c LENGTH 40,
      END OF tys_print_client_user,
      "! <p class="shorttext synchronized">List of PrintClientUser</p>
      tyt_print_client_user TYPE STANDARD TABLE OF tys_print_client_user WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintQueue</p>
      BEGIN OF tys_print_queue,
        "! <em>Key property</em> QueueName
        queue_name              TYPE c LENGTH 32,
        "! Description
        description             TYPE c LENGTH 80,
        "! QueueFormat
        queue_format            TYPE c LENGTH 51,
        "! QueueStatus
        queue_status            TYPE c LENGTH 1,
        "! CreateDateTime
        create_date_time        TYPE timestamp,
        "! LastRetrieveDateTime
        last_retrieve_date_time TYPE timestamp,
        "! TechnicalUserId
        technical_user_id       TYPE c LENGTH 12,
        "! RetentionDayPeriod
        retention_day_period    TYPE int1,
        "! QueueLocationId
        queue_location_id       TYPE c LENGTH 60,
        "! QueueLocationIdType
        queue_location_id_type  TYPE c LENGTH 3,
        "! QueueOMSType
        queue_omstype           TYPE int2,
        "! QueueOMSOwner
        queue_omsowner          TYPE c LENGTH 12,
        "! QueueDestination
        queue_destination       TYPE c LENGTH 60,
        "! QueueNotifyType
        queue_notify_type       TYPE c LENGTH 1,
        "! ItemCount
        item_count              TYPE int4,
        "! QueueDocSize
        queue_doc_size          TYPE p LENGTH 7 DECIMALS 0,
        "! NewItemCount
        new_item_count          TYPE int4,
        "! NewItemsSize
        new_items_size          TYPE p LENGTH 7 DECIMALS 0,
        "! FailedItemCount
        failed_item_count       TYPE int4,
        "! FailedItemsSize
        failed_items_size       TYPE p LENGTH 7 DECIMALS 0,
      END OF tys_print_queue,
      "! <p class="shorttext synchronized">List of PrintQueue</p>
      tyt_print_queue TYPE STANDARD TABLE OF tys_print_queue WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintQueueFormat</p>
      BEGIN OF tys_print_queue_format,
        "! <em>Key property</em> Format
        format      TYPE c LENGTH 51,
        "! Description
        description TYPE c LENGTH 40,
      END OF tys_print_queue_format,
      "! <p class="shorttext synchronized">List of PrintQueueFormat</p>
      tyt_print_queue_format TYPE STANDARD TABLE OF tys_print_queue_format WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintQueueFormatSPAD</p>
      BEGIN OF tys_print_queue_format_spad,
        "! <em>Key property</em> Format
        format        TYPE c LENGTH 51,
        "! <em>Key property</em> OutputDevice
        output_device TYPE c LENGTH 30,
        "! Description
        description   TYPE c LENGTH 64,
      END OF tys_print_queue_format_spad,
      "! <p class="shorttext synchronized">List of PrintQueueFormatSPAD</p>
      tyt_print_queue_format_spad TYPE STANDARD TABLE OF tys_print_queue_format_spad WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintQueueItem</p>
      BEGIN OF tys_print_queue_item,
        "! <em>Key property</em> ItemId
        item_id                   TYPE c LENGTH 32,
        "! QueueName
        queue_name                TYPE c LENGTH 32,
        "! UserId
        user_id                   TYPE c LENGTH 12,
        "! UserDescription
        user_description          TYPE c LENGTH 80,
        "! ItemStatus
        item_status               TYPE c LENGTH 1,
        "! PrintClientStatusDescr
        print_client_status_descr TYPE c LENGTH 80,
        "! CreateDateTime
        create_date_time          TYPE timestamp,
        "! LastChangeDateTime
        last_change_date_time     TYPE p LENGTH 8 DECIMALS 0,
        "! NumberOfCopies
        number_of_copies          TYPE int2,
        "! LogHandle
        log_handle                TYPE c LENGTH 22,
        "! MainDocFileName
        main_doc_file_name        TYPE c LENGTH 120,
        "! DocumentCount
        document_count            TYPE int4,
        "! ItemSize
        item_size                 TYPE p LENGTH 7 DECIMALS 0,
        "! PageCount
        page_count                TYPE int4,
      END OF tys_print_queue_item,
      "! <p class="shorttext synchronized">List of PrintQueueItem</p>
      tyt_print_queue_item TYPE STANDARD TABLE OF tys_print_queue_item WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">PrintQueueItemDocument</p>
      BEGIN OF tys_print_queue_item_documen_2,
        "! <em>Key property</em> ItemId
        item_id        TYPE c LENGTH 32,
        "! <em>Key property</em> CountId
        count_id       TYPE int1,
        "! DocumentName
        document_name  TYPE c LENGTH 120,
        "! DocumentUUID
        document_uuid  TYPE c LENGTH 32,
        "! DocumentClass
        document_class TYPE c LENGTH 10,
        "! DocumentURL
        document_url   TYPE string,
        "! FileSize
        file_size      TYPE p LENGTH 7 DECIMALS 0,
      END OF tys_print_queue_item_documen_2,
      "! <p class="shorttext synchronized">List of PrintQueueItemDocument</p>
      tyt_print_queue_item_documen_2 TYPE STANDARD TABLE OF tys_print_queue_item_documen_2 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueItemStatus</p>
      BEGIN OF tys_queue_item_status,
        "! <em>Key property</em> Status
        status      TYPE c LENGTH 1,
        "! Description
        description TYPE c LENGTH 40,
      END OF tys_queue_item_status,
      "! <p class="shorttext synchronized">List of QueueItemStatus</p>
      tyt_queue_item_status TYPE STANDARD TABLE OF tys_queue_item_status WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueLocationType</p>
      BEGIN OF tys_queue_location_type,
        "! <em>Key property</em> LocationType
        location_type TYPE c LENGTH 3,
        "! Description
        description   TYPE c LENGTH 40,
      END OF tys_queue_location_type,
      "! <p class="shorttext synchronized">List of QueueLocationType</p>
      tyt_queue_location_type TYPE STANDARD TABLE OF tys_queue_location_type WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueNotifyType</p>
      BEGIN OF tys_queue_notify_type,
        "! <em>Key property</em> NotifyType
        notify_type TYPE c LENGTH 1,
        "! Description
        description TYPE c LENGTH 40,
      END OF tys_queue_notify_type,
      "! <p class="shorttext synchronized">List of QueueNotifyType</p>
      tyt_queue_notify_type TYPE STANDARD TABLE OF tys_queue_notify_type WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueOMSNQ</p>
      BEGIN OF tys_queue_omsnq,
        "! <em>Key property</em> Owner
        owner       TYPE c LENGTH 12,
        "! Description
        description TYPE c LENGTH 80,
        "! Destination
        destination TYPE c LENGTH 60,
        "! UserAlias
        user_alias  TYPE c LENGTH 40,
      END OF tys_queue_omsnq,
      "! <p class="shorttext synchronized">List of QueueOMSNQ</p>
      tyt_queue_omsnq TYPE STANDARD TABLE OF tys_queue_omsnq WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueOMSOwner</p>
      BEGIN OF tys_queue_omsowner,
        "! <em>Key property</em> Owner
        owner       TYPE c LENGTH 12,
        "! Description
        description TYPE c LENGTH 80,
        "! UserAlias
        user_alias  TYPE c LENGTH 40,
      END OF tys_queue_omsowner,
      "! <p class="shorttext synchronized">List of QueueOMSOwner</p>
      tyt_queue_omsowner TYPE STANDARD TABLE OF tys_queue_omsowner WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueOMSType</p>
      BEGIN OF tys_queue_omstype,
        "! <em>Key property</em> OMSType
        omstype     TYPE int2,
        "! Description
        description TYPE c LENGTH 60,
      END OF tys_queue_omstype,
      "! <p class="shorttext synchronized">List of QueueOMSType</p>
      tyt_queue_omstype TYPE STANDARD TABLE OF tys_queue_omstype WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">QueueStatus</p>
      BEGIN OF tys_queue_status,
        "! <em>Key property</em> Status
        status      TYPE c LENGTH 1,
        "! Description
        description TYPE c LENGTH 40,
      END OF tys_queue_status,
      "! <p class="shorttext synchronized">List of QueueStatus</p>
      tyt_queue_status TYPE STANDARD TABLE OF tys_queue_status WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__CoverPage</p>
      BEGIN OF tys_sap_cover_page,
        "! <em>Key property</em> Title
        title TYPE c LENGTH 256,
        "! <em>Key property</em> Id
        id    TYPE sysuuid_x16,
        "! <em>Key property</em> Name
        name  TYPE c LENGTH 256,
        "! Value
        value TYPE c LENGTH 256,
      END OF tys_sap_cover_page,
      "! <p class="shorttext synchronized">List of SAP__CoverPage</p>
      tyt_sap_cover_page TYPE STANDARD TABLE OF tys_sap_cover_page WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Currency</p>
      BEGIN OF tys_sap_currency,
        "! <em>Key property</em> CurrencyCode
        currency_code  TYPE c LENGTH 5,
        "! ISOCode
        isocode        TYPE c LENGTH 3,
        "! Text
        text           TYPE c LENGTH 15,
        "! DecimalPlaces
        decimal_places TYPE int1,
      END OF tys_sap_currency,
      "! <p class="shorttext synchronized">List of SAP__Currency</p>
      tyt_sap_currency TYPE STANDARD TABLE OF tys_sap_currency WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__DocumentDescription</p>
      BEGIN OF tys_sap_document_description,
        "! <em>Key property</em> Id
        id         TYPE sysuuid_x16,
        "! CreatedBy
        created_by TYPE c LENGTH 12,
        "! CreatedAt
        created_at TYPE timestamp,
        "! FileName
        file_name  TYPE c LENGTH 256,
        "! Title
        title      TYPE c LENGTH 256,
      END OF tys_sap_document_description,
      "! <p class="shorttext synchronized">List of SAP__DocumentDescription</p>
      tyt_sap_document_description TYPE STANDARD TABLE OF tys_sap_document_description WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Format</p>
      BEGIN OF tys_sap_format,
        "! FitToPage
        fit_to_page TYPE tys_sap_fit_to_page,
        "! <em>Key property</em> Id
        id          TYPE sysuuid_x16,
        "! FontSize
        font_size   TYPE int4,
        "! Orientation
        orientation TYPE c LENGTH 10,
        "! PaperSize
        paper_size  TYPE c LENGTH 10,
        "! BorderSize
        border_size TYPE int4,
        "! MarginSize
        margin_size TYPE int4,
        "! FontName
        font_name   TYPE c LENGTH 255,
        "! Padding
        padding     TYPE int4,
      END OF tys_sap_format,
      "! <p class="shorttext synchronized">List of SAP__Format</p>
      tyt_sap_format TYPE STANDARD TABLE OF tys_sap_format WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Hierarchy</p>
      BEGIN OF tys_sap_hierarchy,
        "! <em>Key property</em> Id
        id                         TYPE sysuuid_x16,
        "! DistanceFromRootElement
        distance_from_root_element TYPE c LENGTH 256,
        "! DrillStateElement
        drill_state_element        TYPE c LENGTH 256,
      END OF tys_sap_hierarchy,
      "! <p class="shorttext synchronized">List of SAP__Hierarchy</p>
      tyt_sap_hierarchy TYPE STANDARD TABLE OF tys_sap_hierarchy WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__PDFFooter</p>
      BEGIN OF tys_sap_pdffooter,
        "! Right
        right  TYPE tys_sap_header_footer_field,
        "! Left
        left   TYPE tys_sap_header_footer_field,
        "! Center
        center TYPE tys_sap_header_footer_field,
        "! <em>Key property</em> Id
        id     TYPE sysuuid_x16,
      END OF tys_sap_pdffooter,
      "! <p class="shorttext synchronized">List of SAP__PDFFooter</p>
      tyt_sap_pdffooter TYPE STANDARD TABLE OF tys_sap_pdffooter WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__PDFHeader</p>
      BEGIN OF tys_sap_pdfheader,
        "! Right
        right  TYPE tys_sap_header_footer_field,
        "! Left
        left   TYPE tys_sap_header_footer_field,
        "! Center
        center TYPE tys_sap_header_footer_field,
        "! <em>Key property</em> Id
        id     TYPE sysuuid_x16,
      END OF tys_sap_pdfheader,
      "! <p class="shorttext synchronized">List of SAP__PDFHeader</p>
      tyt_sap_pdfheader TYPE STANDARD TABLE OF tys_sap_pdfheader WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__PDFStandard</p>
      BEGIN OF tys_sap_pdfstandard,
        "! <em>Key property</em> Id
        id                      TYPE sysuuid_x16,
        "! UsePDFAConformance
        use_pdfaconformance     TYPE abap_bool,
        "! DoEnableAccessibility
        do_enable_accessibility TYPE abap_bool,
      END OF tys_sap_pdfstandard,
      "! <p class="shorttext synchronized">List of SAP__PDFStandard</p>
      tyt_sap_pdfstandard TYPE STANDARD TABLE OF tys_sap_pdfstandard WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Signature</p>
      BEGIN OF tys_sap_signature,
        "! <em>Key property</em> Id
        id      TYPE sysuuid_x16,
        "! DoSign
        do_sign TYPE abap_bool,
        "! Reason
        reason  TYPE c LENGTH 256,
      END OF tys_sap_signature,
      "! <p class="shorttext synchronized">List of SAP__Signature</p>
      tyt_sap_signature TYPE STANDARD TABLE OF tys_sap_signature WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__TableColumns</p>
      BEGIN OF tys_sap_table_columns,
        "! Format
        format               TYPE tys_sap_table_column_format,
        "! <em>Key property</em> Id
        id                   TYPE sysuuid_x16,
        "! <em>Key property</em> Name
        name                 TYPE c LENGTH 256,
        "! <em>Key property</em> Header
        header               TYPE c LENGTH 256,
        "! HorizontalAlignment
        horizontal_alignment TYPE c LENGTH 10,
      END OF tys_sap_table_columns,
      "! <p class="shorttext synchronized">List of SAP__TableColumns</p>
      tyt_sap_table_columns TYPE STANDARD TABLE OF tys_sap_table_columns WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__UnitOfMeasure</p>
      BEGIN OF tys_sap_unit_of_measure,
        "! <em>Key property</em> UnitCode
        unit_code      TYPE c LENGTH 3,
        "! ISOCode
        isocode        TYPE c LENGTH 3,
        "! ExternalCode
        external_code  TYPE c LENGTH 3,
        "! Text
        text           TYPE c LENGTH 30,
        "! DecimalPlaces
        decimal_places TYPE int2,
      END OF tys_sap_unit_of_measure,
      "! <p class="shorttext synchronized">List of SAP__UnitOfMeasure</p>
      tyt_sap_unit_of_measure TYPE STANDARD TABLE OF tys_sap_unit_of_measure WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">SAP__ValueHelp</p>
      BEGIN OF tys_sap_value_help,
        "! <em>Key property</em> VALUEHELP
        valuehelp   TYPE string,
        "! FIELD_VALUE
        field_value TYPE c LENGTH 10,
        "! DESCRIPTION
        description TYPE string,
      END OF tys_sap_value_help,
      "! <p class="shorttext synchronized">List of SAP__ValueHelp</p>
      tyt_sap_value_help TYPE STANDARD TABLE OF tys_sap_value_help WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">TenantURL</p>
      BEGIN OF tys_tenant_url,
        "! <em>Key property</em> TenantID
        tenant_id TYPE c LENGTH 18,
        "! URL
        url       TYPE c LENGTH 255,
      END OF tys_tenant_url,
      "! <p class="shorttext synchronized">List of TenantURL</p>
      tyt_tenant_url TYPE STANDARD TABLE OF tys_tenant_url WITH DEFAULT KEY.


    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the entity sets</p>
      BEGIN OF gcs_entity_set,
        "! ItemDocumentDownloadSet
        "! <br/> Collection of type 'ItemDocumentDownload'
        item_document_download_set TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ITEM_DOCUMENT_DOWNLOAD_SET',
        "! ItemDownloadSet
        "! <br/> Collection of type 'ItemDownload'
        item_download_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ITEM_DOWNLOAD_SET',
        "! PrintClientUserSet
        "! <br/> Collection of type 'PrintClientUser'
        print_client_user_set      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_CLIENT_USER_SET',
        "! PrintQueueFormatSet
        "! <br/> Collection of type 'PrintQueueFormat'
        print_queue_format_set     TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_QUEUE_FORMAT_SET',
        "! PrintQueueFormatSPADSet
        "! <br/> Collection of type 'PrintQueueFormatSPAD'
        print_queue_format_spadset TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_QUEUE_FORMAT_SPADSET',
        "! PrintQueueItemDocumentSet
        "! <br/> Collection of type 'PrintQueueItemDocument'
        print_queue_item_document  TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_QUEUE_ITEM_DOCUMENT',
        "! PrintQueueItemSet
        "! <br/> Collection of type 'PrintQueueItem'
        print_queue_item_set       TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_QUEUE_ITEM_SET',
        "! PrintQueueSet
        "! <br/> Collection of type 'PrintQueue'
        print_queue_set            TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRINT_QUEUE_SET',
        "! QueueItemStatusSet
        "! <br/> Collection of type 'QueueItemStatus'
        queue_item_status_set      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_ITEM_STATUS_SET',
        "! QueueLocationTypeSet
        "! <br/> Collection of type 'QueueLocationType'
        queue_location_type_set    TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_LOCATION_TYPE_SET',
        "! QueueNotifyTypeSet
        "! <br/> Collection of type 'QueueNotifyType'
        queue_notify_type_set      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_NOTIFY_TYPE_SET',
        "! QueueOMSNQSet
        "! <br/> Collection of type 'QueueOMSNQ'
        queue_omsnqset             TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_OMSNQSET',
        "! QueueOMSOwnerSet
        "! <br/> Collection of type 'QueueOMSOwner'
        queue_omsowner_set         TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_OMSOWNER_SET',
        "! QueueOMSTypeSet
        "! <br/> Collection of type 'QueueOMSType'
        queue_omstype_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_OMSTYPE_SET',
        "! QueueStatusSet
        "! <br/> Collection of type 'QueueStatus'
        queue_status_set           TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'QUEUE_STATUS_SET',
        "! SAP__CoverPageSet
        "! <br/> Collection of type 'SAP__CoverPage'
        sap_cover_page_set         TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_COVER_PAGE_SET',
        "! SAP__Currencies
        "! <br/> Collection of type 'SAP__Currency'
        sap_currencies             TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_CURRENCIES',
        "! SAP__FormatSet
        "! <br/> Collection of type 'SAP__Format'
        sap_format_set             TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_FORMAT_SET',
        "! SAP__HierarchySet
        "! <br/> Collection of type 'SAP__Hierarchy'
        sap_hierarchy_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_HIERARCHY_SET',
        "! SAP__MyDocumentDescriptions
        "! <br/> Collection of type 'SAP__DocumentDescription'
        sap_my_document_descriptio TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_MY_DOCUMENT_DESCRIPTIO',
        "! SAP__PDFFooterSet
        "! <br/> Collection of type 'SAP__PDFFooter'
        sap_pdffooter_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_PDFFOOTER_SET',
        "! SAP__PDFHeaderSet
        "! <br/> Collection of type 'SAP__PDFHeader'
        sap_pdfheader_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_PDFHEADER_SET',
        "! SAP__PDFStandardSet
        "! <br/> Collection of type 'SAP__PDFStandard'
        sap_pdfstandard_set        TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_PDFSTANDARD_SET',
        "! SAP__SignatureSet
        "! <br/> Collection of type 'SAP__Signature'
        sap_signature_set          TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_SIGNATURE_SET',
        "! SAP__TableColumnsSet
        "! <br/> Collection of type 'SAP__TableColumns'
        sap_table_columns_set      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_TABLE_COLUMNS_SET',
        "! SAP__UnitsOfMeasure
        "! <br/> Collection of type 'SAP__UnitOfMeasure'
        sap_units_of_measure       TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_UNITS_OF_MEASURE',
        "! SAP__ValueHelpSet
        "! <br/> Collection of type 'SAP__ValueHelp'
        sap_value_help_set         TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'SAP_VALUE_HELP_SET',
        "! TenantURLSet
        "! <br/> Collection of type 'TenantURL'
        tenant_urlset              TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'TENANT_URLSET',
      END OF gcs_entity_set .

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the function imports</p>
      BEGIN OF gcs_function_import,
        "! ChangeItemQueueAssignment
        "! <br/> See structure type {@link ..tys_parameters_1} for the parameters
        change_item_queue_assignme TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'CHANGE_ITEM_QUEUE_ASSIGNME',
        "! ChangeItemStatus
        "! <br/> See structure type {@link ..tys_parameters_2} for the parameters
        change_item_status         TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'CHANGE_ITEM_STATUS',
        "! CreateTestItem
        "! <br/> See structure type {@link ..tys_parameters_3} for the parameters
        create_test_item           TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'CREATE_TEST_ITEM',
        "! ProposePrintClientUserPassword
        propose_print_client_user  TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'PROPOSE_PRINT_CLIENT_USER',
        "! ResumeQueue
        "! <br/> See structure type {@link ..tys_parameters_4} for the parameters
        resume_queue               TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'RESUME_QUEUE',
        "! SetQueueOnHold
        "! <br/> See structure type {@link ..tys_parameters_5} for the parameters
        set_queue_on_hold          TYPE /iwbep/if_cp_runtime_types=>ty_operation_name VALUE 'SET_QUEUE_ON_HOLD',
      END OF gcs_function_import.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the bound functions</p>
      BEGIN OF gcs_bound_function,
         "! Dummy field - Structure must not be empty
         dummy TYPE int1 VALUE 0,
      END OF gcs_bound_function.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for complex types</p>
      BEGIN OF gcs_complex_type,
        "! <p class="shorttext synchronized">Internal names for SAP__FitToPage</p>
        "! See also structure type {@link ..tys_sap_fit_to_page}
        BEGIN OF sap_fit_to_page,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_fit_to_page,
        "! <p class="shorttext synchronized">Internal names for SAP__HeaderFooterField</p>
        "! See also structure type {@link ..tys_sap_header_footer_field}
        BEGIN OF sap_header_footer_field,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_header_footer_field,
        "! <p class="shorttext synchronized">Internal names for SAP__TableColumnFormat</p>
        "! See also structure type {@link ..tys_sap_table_column_format}
        BEGIN OF sap_table_column_format,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_table_column_format,
      END OF gcs_complex_type.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for entity types</p>
      BEGIN OF gcs_entity_type,
        "! <p class="shorttext synchronized">Internal names for ItemDocumentDownload</p>
        "! See also structure type {@link ..tys_item_document_download}
        BEGIN OF item_document_download,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF item_document_download,
        "! <p class="shorttext synchronized">Internal names for ItemDownload</p>
        "! See also structure type {@link ..tys_item_download}
        BEGIN OF item_download,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF item_download,
        "! <p class="shorttext synchronized">Internal names for PrintClientUser</p>
        "! See also structure type {@link ..tys_print_client_user}
        BEGIN OF print_client_user,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF print_client_user,
        "! <p class="shorttext synchronized">Internal names for PrintQueue</p>
        "! See also structure type {@link ..tys_print_queue}
        BEGIN OF print_queue,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Items
            items TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ITEMS',
          END OF navigation,
        END OF print_queue,
        "! <p class="shorttext synchronized">Internal names for PrintQueueFormat</p>
        "! See also structure type {@link ..tys_print_queue_format}
        BEGIN OF print_queue_format,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF print_queue_format,
        "! <p class="shorttext synchronized">Internal names for PrintQueueFormatSPAD</p>
        "! See also structure type {@link ..tys_print_queue_format_spad}
        BEGIN OF print_queue_format_spad,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF print_queue_format_spad,
        "! <p class="shorttext synchronized">Internal names for PrintQueueItem</p>
        "! See also structure type {@link ..tys_print_queue_item}
        BEGIN OF print_queue_item,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! ItemAttachments
            item_attachments TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ITEM_ATTACHMENTS',
            "! ItemDocuments
            item_documents   TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'ITEM_DOCUMENTS',
          END OF navigation,
        END OF print_queue_item,
        "! <p class="shorttext synchronized">Internal names for PrintQueueItemDocument</p>
        "! See also structure type {@link ..tys_print_queue_item_documen_2}
        BEGIN OF print_queue_item_documen_2,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF print_queue_item_documen_2,
        "! <p class="shorttext synchronized">Internal names for QueueItemStatus</p>
        "! See also structure type {@link ..tys_queue_item_status}
        BEGIN OF queue_item_status,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_item_status,
        "! <p class="shorttext synchronized">Internal names for QueueLocationType</p>
        "! See also structure type {@link ..tys_queue_location_type}
        BEGIN OF queue_location_type,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_location_type,
        "! <p class="shorttext synchronized">Internal names for QueueNotifyType</p>
        "! See also structure type {@link ..tys_queue_notify_type}
        BEGIN OF queue_notify_type,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_notify_type,
        "! <p class="shorttext synchronized">Internal names for QueueOMSNQ</p>
        "! See also structure type {@link ..tys_queue_omsnq}
        BEGIN OF queue_omsnq,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_omsnq,
        "! <p class="shorttext synchronized">Internal names for QueueOMSOwner</p>
        "! See also structure type {@link ..tys_queue_omsowner}
        BEGIN OF queue_omsowner,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_omsowner,
        "! <p class="shorttext synchronized">Internal names for QueueOMSType</p>
        "! See also structure type {@link ..tys_queue_omstype}
        BEGIN OF queue_omstype,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_omstype,
        "! <p class="shorttext synchronized">Internal names for QueueStatus</p>
        "! See also structure type {@link ..tys_queue_status}
        BEGIN OF queue_status,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF queue_status,
        "! <p class="shorttext synchronized">Internal names for SAP__CoverPage</p>
        "! See also structure type {@link ..tys_sap_cover_page}
        BEGIN OF sap_cover_page,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_cover_page,
        "! <p class="shorttext synchronized">Internal names for SAP__Currency</p>
        "! See also structure type {@link ..tys_sap_currency}
        BEGIN OF sap_currency,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_currency,
        "! <p class="shorttext synchronized">Internal names for SAP__DocumentDescription</p>
        "! See also structure type {@link ..tys_sap_document_description}
        BEGIN OF sap_document_description,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! CoverPage
            cover_page    TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'COVER_PAGE',
            "! Footer
            footer        TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'FOOTER',
            "! Format
            format        TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'FORMAT',
            "! Header
            header        TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'HEADER',
            "! Hierarchy
            hierarchy     TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'HIERARCHY',
            "! PDFStandard
            pdfstandard   TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'PDFSTANDARD',
            "! Signature
            signature     TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'SIGNATURE',
            "! TableColumns
            table_columns TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'TABLE_COLUMNS',
          END OF navigation,
        END OF sap_document_description,
        "! <p class="shorttext synchronized">Internal names for SAP__Format</p>
        "! See also structure type {@link ..tys_sap_format}
        BEGIN OF sap_format,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_format,
        "! <p class="shorttext synchronized">Internal names for SAP__Hierarchy</p>
        "! See also structure type {@link ..tys_sap_hierarchy}
        BEGIN OF sap_hierarchy,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_hierarchy,
        "! <p class="shorttext synchronized">Internal names for SAP__PDFFooter</p>
        "! See also structure type {@link ..tys_sap_pdffooter}
        BEGIN OF sap_pdffooter,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_pdffooter,
        "! <p class="shorttext synchronized">Internal names for SAP__PDFHeader</p>
        "! See also structure type {@link ..tys_sap_pdfheader}
        BEGIN OF sap_pdfheader,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_pdfheader,
        "! <p class="shorttext synchronized">Internal names for SAP__PDFStandard</p>
        "! See also structure type {@link ..tys_sap_pdfstandard}
        BEGIN OF sap_pdfstandard,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_pdfstandard,
        "! <p class="shorttext synchronized">Internal names for SAP__Signature</p>
        "! See also structure type {@link ..tys_sap_signature}
        BEGIN OF sap_signature,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_signature,
        "! <p class="shorttext synchronized">Internal names for SAP__TableColumns</p>
        "! See also structure type {@link ..tys_sap_table_columns}
        BEGIN OF sap_table_columns,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_table_columns,
        "! <p class="shorttext synchronized">Internal names for SAP__UnitOfMeasure</p>
        "! See also structure type {@link ..tys_sap_unit_of_measure}
        BEGIN OF sap_unit_of_measure,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_unit_of_measure,
        "! <p class="shorttext synchronized">Internal names for SAP__ValueHelp</p>
        "! See also structure type {@link ..tys_sap_value_help}
        BEGIN OF sap_value_help,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_value_help,
        "! <p class="shorttext synchronized">Internal names for TenantURL</p>
        "! See also structure type {@link ..tys_tenant_url}
        BEGIN OF tenant_url,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF tenant_url,
      END OF gcs_entity_type.


    METHODS /iwbep/if_v4_mp_basic_pm~define REDEFINITION.


  PRIVATE SECTION.

    "! <p class="shorttext synchronized">Model</p>
    DATA mo_model TYPE REF TO /iwbep/if_v4_pm_model.


    "! <p class="shorttext synchronized">Define SAP__FitToPage</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_fit_to_page RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__HeaderFooterField</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_header_footer_field RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__TableColumnFormat</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_table_column_format RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ItemDocumentDownload</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_item_document_download RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ItemDownload</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_item_download RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintClientUser</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_client_user RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintQueue</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_queue RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintQueueFormat</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_queue_format RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintQueueFormatSPAD</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_queue_format_spad RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintQueueItem</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_queue_item RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define PrintQueueItemDocument</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_print_queue_item_documen_2 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueItemStatus</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_item_status RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueLocationType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_location_type RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueNotifyType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_notify_type RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueOMSNQ</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_omsnq RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueOMSOwner</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_omsowner RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueOMSType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_omstype RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define QueueStatus</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_queue_status RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__CoverPage</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_cover_page RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Currency</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_currency RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__DocumentDescription</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_document_description RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Format</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_format RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Hierarchy</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_hierarchy RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__PDFFooter</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_pdffooter RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__PDFHeader</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_pdfheader RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__PDFStandard</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_pdfstandard RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Signature</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_signature RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__TableColumns</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_table_columns RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__UnitOfMeasure</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_unit_of_measure RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__ValueHelp</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_value_help RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define TenantURL</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_tenant_url RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ChangeItemQueueAssignment</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_change_item_queue_assignme RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ChangeItemStatus</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_change_item_status RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define CreateTestItem</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_create_test_item RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ProposePrintClientUserPassword</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_propose_print_client_user RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ResumeQueue</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_resume_queue RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SetQueueOnHold</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_set_queue_on_hold RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define all primitive types</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS define_primitive_types RAISING /iwbep/cx_gateway.

ENDCLASS.



CLASS ZOPD_PRINT_QUEUE_SCOM IMPLEMENTATION.


  METHOD /iwbep/if_v4_mp_basic_pm~define.

    mo_model = io_model.
    mo_model->set_schema_namespace( 'APS_OM_PRINT_QUEUE_SRV' ) ##NO_TEXT.

    def_sap_fit_to_page( ).
    def_sap_header_footer_field( ).
    def_sap_table_column_format( ).
    def_item_document_download( ).
    def_item_download( ).
    def_print_client_user( ).
    def_print_queue( ).
    def_print_queue_format( ).
    def_print_queue_format_spad( ).
    def_print_queue_item( ).
    def_print_queue_item_documen_2( ).
    def_queue_item_status( ).
    def_queue_location_type( ).
    def_queue_notify_type( ).
    def_queue_omsnq( ).
    def_queue_omsowner( ).
    def_queue_omstype( ).
    def_queue_status( ).
    def_sap_cover_page( ).
    def_sap_currency( ).
    def_sap_document_description( ).
    def_sap_format( ).
    def_sap_hierarchy( ).
    def_sap_pdffooter( ).
    def_sap_pdfheader( ).
    def_sap_pdfstandard( ).
    def_sap_signature( ).
    def_sap_table_columns( ).
    def_sap_unit_of_measure( ).
    def_sap_value_help( ).
    def_tenant_url( ).
    def_change_item_queue_assignme( ).
    def_change_item_status( ).
    def_create_test_item( ).
    def_propose_print_client_user( ).
    def_resume_queue( ).
    def_set_queue_on_hold( ).
    define_primitive_types( ).

  ENDMETHOD.


  METHOD define_primitive_types.

    DATA lo_primitive_type TYPE REF TO /iwbep/if_v4_pm_prim_type.


    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ITEM_ID'
                            iv_element             = VALUE tys_types_for_prim_types-item_id( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ITEM_ID_2'
                            iv_element             = VALUE tys_types_for_prim_types-item_id_2( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'QUEUE_NAME'
                            iv_element             = VALUE tys_types_for_prim_types-queue_name( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'QUEUE_NAME_2'
                            iv_element             = VALUE tys_types_for_prim_types-queue_name_2( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'QUEUE_NAME_3'
                            iv_element             = VALUE tys_types_for_prim_types-queue_name_3( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'QUEUE_NAME_4'
                            iv_element             = VALUE tys_types_for_prim_types-queue_name_4( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'TARGET_QUEUE_NAME'
                            iv_element             = VALUE tys_types_for_prim_types-target_queue_name( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'TARGET_STATUS'
                            iv_element             = VALUE tys_types_for_prim_types-target_status( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_type->set_scale_variable( ).

  ENDMETHOD.


  METHOD def_change_item_queue_assignme.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'CHANGE_ITEM_QUEUE_ASSIGNME' ).
    lo_function->set_edm_name( 'ChangeItemQueueAssignment' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'CHANGE_ITEM_QUEUE_ASSIGNME' ).
    lo_function_import->set_edm_name( 'ChangeItemQueueAssignment' ) ##NO_TEXT.


    lo_parameter = lo_function->create_parameter( 'ITEM_ID' ).
    lo_parameter->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ITEM_ID' ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_function->create_parameter( 'TARGET_QUEUE_NAME' ).
    lo_parameter->set_edm_name( 'TargetQueueName' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'TARGET_QUEUE_NAME' ).
    lo_parameter->set_is_nullable( ).

    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_QUEUE_ITEM' ).

  ENDMETHOD.


  METHOD def_change_item_status.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'CHANGE_ITEM_STATUS' ).
    lo_function->set_edm_name( 'ChangeItemStatus' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'CHANGE_ITEM_STATUS' ).
    lo_function_import->set_edm_name( 'ChangeItemStatus' ) ##NO_TEXT.


    lo_parameter = lo_function->create_parameter( 'QUEUE_NAME' ).
    lo_parameter->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'QUEUE_NAME_4' ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_function->create_parameter( 'ITEM_ID' ).
    lo_parameter->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ITEM_ID_2' ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_function->create_parameter( 'TARGET_STATUS' ).
    lo_parameter->set_edm_name( 'TargetStatus' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'TARGET_STATUS' ).
    lo_parameter->set_is_nullable( ).

    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_QUEUE_ITEM' ).

  ENDMETHOD.


  METHOD def_create_test_item.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'CREATE_TEST_ITEM' ).
    lo_function->set_edm_name( 'CreateTestItem' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'CREATE_TEST_ITEM' ).
    lo_function_import->set_edm_name( 'CreateTestItem' ) ##NO_TEXT.


    lo_parameter = lo_function->create_parameter( 'QUEUE_NAME' ).
    lo_parameter->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'QUEUE_NAME_3' ).
    lo_parameter->set_is_nullable( ).

    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_QUEUE_ITEM' ).

  ENDMETHOD.


  METHOD def_item_document_download.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ITEM_DOCUMENT_DOWNLOAD'
                                    is_structure              = VALUE tys_item_document_download( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ItemDocumentDownload' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'ITEM_DOCUMENT_DOWNLOAD_SET' ).
    lo_entity_set->set_edm_name( 'ItemDocumentDownloadSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_ID' ).
    lo_primitive_property->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'COUNT_ID' ).
    lo_primitive_property->set_edm_name( 'CountId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOWNLOAD_BINARY' ).
    lo_primitive_property->set_edm_name( 'DownloadBinary' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Binary' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MIME_TYPE' ).
    lo_primitive_property->set_edm_name( 'MimeType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 100 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_item_download.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ITEM_DOWNLOAD'
                                    is_structure              = VALUE tys_item_download( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ItemDownload' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'ITEM_DOWNLOAD_SET' ).
    lo_entity_set->set_edm_name( 'ItemDownloadSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_ID' ).
    lo_primitive_property->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOWNLOAD_BINARY' ).
    lo_primitive_property->set_edm_name( 'DownloadBinary' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Binary' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MIME_TYPE' ).
    lo_primitive_property->set_edm_name( 'MimeType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 100 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_print_client_user.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_CLIENT_USER'
                                    is_structure              = VALUE tys_print_client_user( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintClientUser' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_CLIENT_USER_SET' ).
    lo_entity_set->set_edm_name( 'PrintClientUserSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NAME' ).
    lo_primitive_property->set_edm_name( 'Name' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'IS_LOCKED_INDICATOR' ).
    lo_primitive_property->set_edm_name( 'IsLockedIndicator' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NEW_PASSWORD' ).
    lo_primitive_property->set_edm_name( 'NewPassword' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_print_queue.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_QUEUE'
                                    is_structure              = VALUE tys_print_queue( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintQueue' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_QUEUE_SET' ).
    lo_entity_set->set_edm_name( 'PrintQueueSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_NAME' ).
    lo_primitive_property->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_FORMAT' ).
    lo_primitive_property->set_edm_name( 'QueueFormat' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 51 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_STATUS' ).
    lo_primitive_property->set_edm_name( 'QueueStatus' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATE_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'CreateDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type_v2( 'DateTime' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LAST_RETRIEVE_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'LastRetrieveDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type_v2( 'DateTime' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'TECHNICAL_USER_ID' ).
    lo_primitive_property->set_edm_name( 'TechnicalUserId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'RETENTION_DAY_PERIOD' ).
    lo_primitive_property->set_edm_name( 'RetentionDayPeriod' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_LOCATION_ID' ).
    lo_primitive_property->set_edm_name( 'QueueLocationId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 60 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_LOCATION_ID_TYPE' ).
    lo_primitive_property->set_edm_name( 'QueueLocationIdType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_OMSTYPE' ).
    lo_primitive_property->set_edm_name( 'QueueOMSType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int16' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_OMSOWNER' ).
    lo_primitive_property->set_edm_name( 'QueueOMSOwner' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_DESTINATION' ).
    lo_primitive_property->set_edm_name( 'QueueDestination' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 60 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_NOTIFY_TYPE' ).
    lo_primitive_property->set_edm_name( 'QueueNotifyType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_COUNT' ).
    lo_primitive_property->set_edm_name( 'ItemCount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_DOC_SIZE' ).
    lo_primitive_property->set_edm_name( 'QueueDocSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NEW_ITEM_COUNT' ).
    lo_primitive_property->set_edm_name( 'NewItemCount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NEW_ITEMS_SIZE' ).
    lo_primitive_property->set_edm_name( 'NewItemsSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FAILED_ITEM_COUNT' ).
    lo_primitive_property->set_edm_name( 'FailedItemCount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FAILED_ITEMS_SIZE' ).
    lo_primitive_property->set_edm_name( 'FailedItemsSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 12 ) ##NUMBER_OK.

    lo_navigation_property = lo_entity_type->create_navigation_property( 'ITEMS' ).
    lo_navigation_property->set_edm_name( 'Items' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'PRINT_QUEUE_ITEM' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).

  ENDMETHOD.


  METHOD def_print_queue_format.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_QUEUE_FORMAT'
                                    is_structure              = VALUE tys_print_queue_format( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintQueueFormat' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_QUEUE_FORMAT_SET' ).
    lo_entity_set->set_edm_name( 'PrintQueueFormatSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'FORMAT' ).
    lo_primitive_property->set_edm_name( 'Format' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 51 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_print_queue_format_spad.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_QUEUE_FORMAT_SPAD'
                                    is_structure              = VALUE tys_print_queue_format_spad( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintQueueFormatSPAD' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_QUEUE_FORMAT_SPADSET' ).
    lo_entity_set->set_edm_name( 'PrintQueueFormatSPADSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'FORMAT' ).
    lo_primitive_property->set_edm_name( 'Format' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 51 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'OUTPUT_DEVICE' ).
    lo_primitive_property->set_edm_name( 'OutputDevice' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 30 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 64 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_print_queue_item.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_QUEUE_ITEM'
                                    is_structure              = VALUE tys_print_queue_item( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintQueueItem' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_QUEUE_ITEM_SET' ).
    lo_entity_set->set_edm_name( 'PrintQueueItemSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_ID' ).
    lo_primitive_property->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'QUEUE_NAME' ).
    lo_primitive_property->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'USER_ID' ).
    lo_primitive_property->set_edm_name( 'UserId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'USER_DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'UserDescription' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_STATUS' ).
    lo_primitive_property->set_edm_name( 'ItemStatus' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRINT_CLIENT_STATUS_DESCR' ).
    lo_primitive_property->set_edm_name( 'PrintClientStatusDescr' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATE_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'CreateDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LAST_CHANGE_DATE_TIME' ).
    lo_primitive_property->set_edm_name( 'LastChangeDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 15 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NUMBER_OF_COPIES' ).
    lo_primitive_property->set_edm_name( 'NumberOfCopies' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int16' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LOG_HANDLE' ).
    lo_primitive_property->set_edm_name( 'LogHandle' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 22 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MAIN_DOC_FILE_NAME' ).
    lo_primitive_property->set_edm_name( 'MainDocFileName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 120 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOCUMENT_COUNT' ).
    lo_primitive_property->set_edm_name( 'DocumentCount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_SIZE' ).
    lo_primitive_property->set_edm_name( 'ItemSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PAGE_COUNT' ).
    lo_primitive_property->set_edm_name( 'PageCount' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_navigation_property = lo_entity_type->create_navigation_property( 'ITEM_ATTACHMENTS' ).
    lo_navigation_property->set_edm_name( 'ItemAttachments' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'PRINT_QUEUE_ITEM_DOCUMEN_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'ITEM_DOCUMENTS' ).
    lo_navigation_property->set_edm_name( 'ItemDocuments' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'PRINT_QUEUE_ITEM_DOCUMEN_2' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).

  ENDMETHOD.


  METHOD def_print_queue_item_documen_2.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'PRINT_QUEUE_ITEM_DOCUMEN_2'
                                    is_structure              = VALUE tys_print_queue_item_documen_2( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'PrintQueueItemDocument' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRINT_QUEUE_ITEM_DOCUMENT' ).
    lo_entity_set->set_edm_name( 'PrintQueueItemDocumentSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ITEM_ID' ).
    lo_primitive_property->set_edm_name( 'ItemId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'COUNT_ID' ).
    lo_primitive_property->set_edm_name( 'CountId' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOCUMENT_NAME' ).
    lo_primitive_property->set_edm_name( 'DocumentName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 120 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOCUMENT_UUID' ).
    lo_primitive_property->set_edm_name( 'DocumentUUID' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 32 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOCUMENT_CLASS' ).
    lo_primitive_property->set_edm_name( 'DocumentClass' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DOCUMENT_URL' ).
    lo_primitive_property->set_edm_name( 'DocumentURL' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1333 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FILE_SIZE' ).
    lo_primitive_property->set_edm_name( 'FileSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 12 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_propose_print_client_user.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'PROPOSE_PRINT_CLIENT_USER' ).
    lo_function->set_edm_name( 'ProposePrintClientUserPassword' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'PROPOSE_PRINT_CLIENT_USER' ).
    lo_function_import->set_edm_name( 'ProposePrintClientUserPassword' ) ##NO_TEXT.


    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_CLIENT_USER' ).

  ENDMETHOD.


  METHOD def_queue_item_status.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_ITEM_STATUS'
                                    is_structure              = VALUE tys_queue_item_status( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueItemStatus' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_ITEM_STATUS_SET' ).
    lo_entity_set->set_edm_name( 'QueueItemStatusSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'STATUS' ).
    lo_primitive_property->set_edm_name( 'Status' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_location_type.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_LOCATION_TYPE'
                                    is_structure              = VALUE tys_queue_location_type( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueLocationType' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_LOCATION_TYPE_SET' ).
    lo_entity_set->set_edm_name( 'QueueLocationTypeSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'LOCATION_TYPE' ).
    lo_primitive_property->set_edm_name( 'LocationType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_notify_type.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_NOTIFY_TYPE'
                                    is_structure              = VALUE tys_queue_notify_type( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueNotifyType' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_NOTIFY_TYPE_SET' ).
    lo_entity_set->set_edm_name( 'QueueNotifyTypeSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'NOTIFY_TYPE' ).
    lo_primitive_property->set_edm_name( 'NotifyType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_omsnq.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_OMSNQ'
                                    is_structure              = VALUE tys_queue_omsnq( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueOMSNQ' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_OMSNQSET' ).
    lo_entity_set->set_edm_name( 'QueueOMSNQSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'OWNER' ).
    lo_primitive_property->set_edm_name( 'Owner' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESTINATION' ).
    lo_primitive_property->set_edm_name( 'Destination' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 60 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'USER_ALIAS' ).
    lo_primitive_property->set_edm_name( 'UserAlias' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_omsowner.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_OMSOWNER'
                                    is_structure              = VALUE tys_queue_omsowner( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueOMSOwner' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_OMSOWNER_SET' ).
    lo_entity_set->set_edm_name( 'QueueOMSOwnerSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'OWNER' ).
    lo_primitive_property->set_edm_name( 'Owner' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 80 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'USER_ALIAS' ).
    lo_primitive_property->set_edm_name( 'UserAlias' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_omstype.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_OMSTYPE'
                                    is_structure              = VALUE tys_queue_omstype( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueOMSType' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_OMSTYPE_SET' ).
    lo_entity_set->set_edm_name( 'QueueOMSTypeSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'OMSTYPE' ).
    lo_primitive_property->set_edm_name( 'OMSType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int16' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 60 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_queue_status.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'QUEUE_STATUS'
                                    is_structure              = VALUE tys_queue_status( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'QueueStatus' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'QUEUE_STATUS_SET' ).
    lo_entity_set->set_edm_name( 'QueueStatusSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'STATUS' ).
    lo_primitive_property->set_edm_name( 'Status' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'Description' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_resume_queue.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'RESUME_QUEUE' ).
    lo_function->set_edm_name( 'ResumeQueue' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'RESUME_QUEUE' ).
    lo_function_import->set_edm_name( 'ResumeQueue' ) ##NO_TEXT.


    lo_parameter = lo_function->create_parameter( 'QUEUE_NAME' ).
    lo_parameter->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'QUEUE_NAME_2' ).
    lo_parameter->set_is_nullable( ).

    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_QUEUE' ).

  ENDMETHOD.


  METHOD def_sap_cover_page.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_COVER_PAGE'
                                    is_structure              = VALUE tys_sap_cover_page( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__CoverPage' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_COVER_PAGE_SET' ).
    lo_entity_set->set_edm_name( 'SAP__CoverPageSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'TITLE' ).
    lo_primitive_property->set_edm_name( 'Title' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NAME' ).
    lo_primitive_property->set_edm_name( 'Name' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'VALUE' ).
    lo_primitive_property->set_edm_name( 'Value' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_sap_currency.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_CURRENCY'
                                    is_structure              = VALUE tys_sap_currency( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__Currency' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_CURRENCIES' ).
    lo_entity_set->set_edm_name( 'SAP__Currencies' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'CURRENCY_CODE' ).
    lo_primitive_property->set_edm_name( 'CurrencyCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 5 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ISOCODE' ).
    lo_primitive_property->set_edm_name( 'ISOCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'TEXT' ).
    lo_primitive_property->set_edm_name( 'Text' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 15 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DECIMAL_PLACES' ).
    lo_primitive_property->set_edm_name( 'DecimalPlaces' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_sap_document_description.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_DOCUMENT_DESCRIPTION'
                                    is_structure              = VALUE tys_sap_document_description( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__DocumentDescription' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_MY_DOCUMENT_DESCRIPTIO' ).
    lo_entity_set->set_edm_name( 'SAP__MyDocumentDescriptions' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATED_BY' ).
    lo_primitive_property->set_edm_name( 'CreatedBy' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 12 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'CREATED_AT' ).
    lo_primitive_property->set_edm_name( 'CreatedAt' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type_v2( 'DateTime' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FILE_NAME' ).
    lo_primitive_property->set_edm_name( 'FileName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'TITLE' ).
    lo_primitive_property->set_edm_name( 'Title' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

    lo_navigation_property = lo_entity_type->create_navigation_property( 'COVER_PAGE' ).
    lo_navigation_property->set_edm_name( 'CoverPage' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_COVER_PAGE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'FOOTER' ).
    lo_navigation_property->set_edm_name( 'Footer' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_PDFFOOTER' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'FORMAT' ).
    lo_navigation_property->set_edm_name( 'Format' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_FORMAT' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'HEADER' ).
    lo_navigation_property->set_edm_name( 'Header' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_PDFHEADER' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'HIERARCHY' ).
    lo_navigation_property->set_edm_name( 'Hierarchy' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_HIERARCHY' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'PDFSTANDARD' ).
    lo_navigation_property->set_edm_name( 'PDFStandard' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_PDFSTANDARD' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'SIGNATURE' ).
    lo_navigation_property->set_edm_name( 'Signature' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_SIGNATURE' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_one ).

    lo_navigation_property = lo_entity_type->create_navigation_property( 'TABLE_COLUMNS' ).
    lo_navigation_property->set_edm_name( 'TableColumns' ) ##NO_TEXT.
    lo_navigation_property->set_target_entity_type_name( 'SAP_TABLE_COLUMNS' ).
    lo_navigation_property->set_target_multiplicity( /iwbep/if_v4_pm_types=>gcs_nav_multiplicity-to_many_optional ).

  ENDMETHOD.


  METHOD def_sap_fit_to_page.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'SAP_FIT_TO_PAGE'
                                    is_structure              = VALUE tys_sap_fit_to_page( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'SAP__FitToPage' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'ERROR_RECOVERY_BEHAVIOR' ).
    lo_primitive_property->set_edm_name( 'ErrorRecoveryBehavior' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 8 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'IS_ENABLED' ).
    lo_primitive_property->set_edm_name( 'IsEnabled' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'MINIMUM_FONT_SIZE' ).
    lo_primitive_property->set_edm_name( 'MinimumFontSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_sap_format.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_FORMAT'
                                    is_structure              = VALUE tys_sap_format( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__Format' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_FORMAT_SET' ).
    lo_entity_set->set_edm_name( 'SAP__FormatSet' ) ##NO_TEXT.


    lo_complex_property = lo_entity_type->create_complex_property( 'FIT_TO_PAGE' ).
    lo_complex_property->set_edm_name( 'FitToPage' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_FIT_TO_PAGE' ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FONT_SIZE' ).
    lo_primitive_property->set_edm_name( 'FontSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ORIENTATION' ).
    lo_primitive_property->set_edm_name( 'Orientation' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PAPER_SIZE' ).
    lo_primitive_property->set_edm_name( 'PaperSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BORDER_SIZE' ).
    lo_primitive_property->set_edm_name( 'BorderSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MARGIN_SIZE' ).
    lo_primitive_property->set_edm_name( 'MarginSize' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FONT_NAME' ).
    lo_primitive_property->set_edm_name( 'FontName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 255 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PADDING' ).
    lo_primitive_property->set_edm_name( 'Padding' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int32' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_sap_header_footer_field.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'SAP_HEADER_FOOTER_FIELD'
                                    is_structure              = VALUE tys_sap_header_footer_field( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'SAP__HeaderFooterField' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'TYPE' ).
    lo_primitive_property->set_edm_name( 'Type' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_sap_hierarchy.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_HIERARCHY'
                                    is_structure              = VALUE tys_sap_hierarchy( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__Hierarchy' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_HIERARCHY_SET' ).
    lo_entity_set->set_edm_name( 'SAP__HierarchySet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DISTANCE_FROM_ROOT_ELEMENT' ).
    lo_primitive_property->set_edm_name( 'DistanceFromRootElement' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DRILL_STATE_ELEMENT' ).
    lo_primitive_property->set_edm_name( 'DrillStateElement' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_sap_pdffooter.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_PDFFOOTER'
                                    is_structure              = VALUE tys_sap_pdffooter( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__PDFFooter' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_PDFFOOTER_SET' ).
    lo_entity_set->set_edm_name( 'SAP__PDFFooterSet' ) ##NO_TEXT.


    lo_complex_property = lo_entity_type->create_complex_property( 'RIGHT' ).
    lo_complex_property->set_edm_name( 'Right' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_complex_property = lo_entity_type->create_complex_property( 'LEFT' ).
    lo_complex_property->set_edm_name( 'Left' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_complex_property = lo_entity_type->create_complex_property( 'CENTER' ).
    lo_complex_property->set_edm_name( 'Center' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

  ENDMETHOD.


  METHOD def_sap_pdfheader.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_PDFHEADER'
                                    is_structure              = VALUE tys_sap_pdfheader( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__PDFHeader' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_PDFHEADER_SET' ).
    lo_entity_set->set_edm_name( 'SAP__PDFHeaderSet' ) ##NO_TEXT.


    lo_complex_property = lo_entity_type->create_complex_property( 'RIGHT' ).
    lo_complex_property->set_edm_name( 'Right' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_complex_property = lo_entity_type->create_complex_property( 'LEFT' ).
    lo_complex_property->set_edm_name( 'Left' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_complex_property = lo_entity_type->create_complex_property( 'CENTER' ).
    lo_complex_property->set_edm_name( 'Center' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_HEADER_FOOTER_FIELD' ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

  ENDMETHOD.


  METHOD def_sap_pdfstandard.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_PDFSTANDARD'
                                    is_structure              = VALUE tys_sap_pdfstandard( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__PDFStandard' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_PDFSTANDARD_SET' ).
    lo_entity_set->set_edm_name( 'SAP__PDFStandardSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'USE_PDFACONFORMANCE' ).
    lo_primitive_property->set_edm_name( 'UsePDFAConformance' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DO_ENABLE_ACCESSIBILITY' ).
    lo_primitive_property->set_edm_name( 'DoEnableAccessibility' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_sap_signature.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_SIGNATURE'
                                    is_structure              = VALUE tys_sap_signature( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__Signature' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_SIGNATURE_SET' ).
    lo_entity_set->set_edm_name( 'SAP__SignatureSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DO_SIGN' ).
    lo_primitive_property->set_edm_name( 'DoSign' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'REASON' ).
    lo_primitive_property->set_edm_name( 'Reason' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_sap_table_columns.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_TABLE_COLUMNS'
                                    is_structure              = VALUE tys_sap_table_columns( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__TableColumns' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_TABLE_COLUMNS_SET' ).
    lo_entity_set->set_edm_name( 'SAP__TableColumnsSet' ) ##NO_TEXT.


    lo_complex_property = lo_entity_type->create_complex_property( 'FORMAT' ).
    lo_complex_property->set_edm_name( 'Format' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_TABLE_COLUMN_FORMAT' ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ID' ).
    lo_primitive_property->set_edm_name( 'Id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Guid' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NAME' ).
    lo_primitive_property->set_edm_name( 'Name' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HEADER' ).
    lo_primitive_property->set_edm_name( 'Header' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 256 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'HORIZONTAL_ALIGNMENT' ).
    lo_primitive_property->set_edm_name( 'HorizontalAlignment' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_sap_table_column_format.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'SAP_TABLE_COLUMN_FORMAT'
                                    is_structure              = VALUE tys_sap_table_column_format( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'SAP__TableColumnFormat' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'DISPLAY_FORMAT' ).
    lo_primitive_property->set_edm_name( 'DisplayFormat' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'IANATIMEZONE' ).
    lo_primitive_property->set_edm_name( 'IANATimezone' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'IANATIMEZONE_PROPERTY' ).
    lo_primitive_property->set_edm_name( 'IANATimezoneProperty' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_sap_unit_of_measure.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_UNIT_OF_MEASURE'
                                    is_structure              = VALUE tys_sap_unit_of_measure( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__UnitOfMeasure' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_UNITS_OF_MEASURE' ).
    lo_entity_set->set_edm_name( 'SAP__UnitsOfMeasure' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'UNIT_CODE' ).
    lo_primitive_property->set_edm_name( 'UnitCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ISOCODE' ).
    lo_primitive_property->set_edm_name( 'ISOCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'EXTERNAL_CODE' ).
    lo_primitive_property->set_edm_name( 'ExternalCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'TEXT' ).
    lo_primitive_property->set_edm_name( 'Text' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 30 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DECIMAL_PLACES' ).
    lo_primitive_property->set_edm_name( 'DecimalPlaces' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Int16' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_sap_value_help.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'SAP_VALUE_HELP'
                                    is_structure              = VALUE tys_sap_value_help( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'SAP__ValueHelp' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'SAP_VALUE_HELP_SET' ).
    lo_entity_set->set_edm_name( 'SAP__ValueHelpSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'VALUEHELP' ).
    lo_primitive_property->set_edm_name( 'VALUEHELP' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FIELD_VALUE' ).
    lo_primitive_property->set_edm_name( 'FIELD_VALUE' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'DESCRIPTION' ).
    lo_primitive_property->set_edm_name( 'DESCRIPTION' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_set_queue_on_hold.

    DATA:
      lo_function        TYPE REF TO /iwbep/if_v4_pm_function,
      lo_function_import TYPE REF TO /iwbep/if_v4_pm_func_imp,
      lo_parameter       TYPE REF TO /iwbep/if_v4_pm_func_param,
      lo_return          TYPE REF TO /iwbep/if_v4_pm_func_return.


    lo_function = mo_model->create_function( 'SET_QUEUE_ON_HOLD' ).
    lo_function->set_edm_name( 'SetQueueOnHold' ) ##NO_TEXT.

    lo_function_import = lo_function->create_function_import( 'SET_QUEUE_ON_HOLD' ).
    lo_function_import->set_edm_name( 'SetQueueOnHold' ) ##NO_TEXT.


    lo_parameter = lo_function->create_parameter( 'QUEUE_NAME' ).
    lo_parameter->set_edm_name( 'QueueName' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'QUEUE_NAME' ).
    lo_parameter->set_is_nullable( ).

    lo_return = lo_function->create_return( ).
    lo_return->set_entity_type( 'PRINT_QUEUE' ).

  ENDMETHOD.


  METHOD def_tenant_url.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'TENANT_URL'
                                    is_structure              = VALUE tys_tenant_url( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'TenantURL' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'TENANT_URLSET' ).
    lo_entity_set->set_edm_name( 'TenantURLSet' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'TENANT_ID' ).
    lo_primitive_property->set_edm_name( 'TenantID' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 18 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'URL' ).
    lo_primitive_property->set_edm_name( 'URL' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 255 ) ##NUMBER_OK.

  ENDMETHOD.
ENDCLASS.
