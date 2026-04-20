"! <p class="shorttext synchronized">Consumption model for client proxy - generated</p>
"! This class has been generated based on the metadata with namespace
"! <em>com.sap.gateway.srvd_a2x.zsd_bed_status_api.v0001</em>
CLASS zscom_bed_status_api DEFINITION
  PUBLIC
  INHERITING FROM /iwbep/cl_v4_abs_pm_model_prov
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      "! <p class="shorttext synchronized">ZHIMS_BED_STATUS_APIType</p>
      BEGIN OF tys_zhims_bed_status_apitype,
        "! <em>Key property</em> bedid
        bedid     TYPE c LENGTH 10,
        "! bedtype
        bedtype   TYPE c LENGTH 30,
        "! location
        location  TYPE c LENGTH 20,
        "! floor
        floor     TYPE c LENGTH 20,
        "! wardno
        wardno    TYPE c LENGTH 10,
        "! status
        status    TYPE c LENGTH 40,
        "! patientid
        patientid TYPE c LENGTH 10,
        "! reg_id
        reg_id    TYPE c LENGTH 10,
        "! name
        name      TYPE c LENGTH 100,
        "! age
        age       TYPE c LENGTH 10,
        "! gender
        gender    TYPE c LENGTH 10,
        "! under_doc
        under_doc TYPE c LENGTH 50,
      END OF tys_zhims_bed_status_apitype,
      "! <p class="shorttext synchronized">List of ZHIMS_BED_STATUS_APIType</p>
      tyt_zhims_bed_status_apitype TYPE STANDARD TABLE OF tys_zhims_bed_status_apitype WITH DEFAULT KEY.


    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the entity sets</p>
      BEGIN OF gcs_entity_set,
        "! ZHIMS_BED_STATUS_API
        "! <br/> Collection of type 'ZHIMS_BED_STATUS_APIType'
        zhims_bed_status_api TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'ZHIMS_BED_STATUS_API',
      END OF gcs_entity_set .

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for entity types</p>
      BEGIN OF gcs_entity_type,
        "! <p class="shorttext synchronized">Internal names for ZHIMS_BED_STATUS_APIType</p>
        "! See also structure type {@link ..tys_zhims_bed_status_apitype}
        BEGIN OF zhims_bed_status_apitype,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF zhims_bed_status_apitype,
      END OF gcs_entity_type.


    METHODS /iwbep/if_v4_mp_basic_pm~define REDEFINITION.


  PRIVATE SECTION.

    "! <p class="shorttext synchronized">Model</p>
    DATA mo_model TYPE REF TO /iwbep/if_v4_pm_model.


    "! <p class="shorttext synchronized">Define ZHIMS_BED_STATUS_APIType</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_zhims_bed_status_apitype RAISING /iwbep/cx_gateway.

ENDCLASS.



CLASS ZSCOM_BED_STATUS_API IMPLEMENTATION.


  METHOD /iwbep/if_v4_mp_basic_pm~define.

    mo_model = io_model.
    mo_model->set_schema_namespace( 'com.sap.gateway.srvd_a2x.zsd_bed_status_api.v0001' ) ##NO_TEXT.

    def_zhims_bed_status_apitype( ).

  ENDMETHOD.


  METHOD def_zhims_bed_status_apitype.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ZHIMS_BED_STATUS_APITYPE'
                                    is_structure              = VALUE tys_zhims_bed_status_apitype( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ZHIMS_BED_STATUS_APIType' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'ZHIMS_BED_STATUS_API' ).
    lo_entity_set->set_edm_name( 'ZHIMS_BED_STATUS_API' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'BEDID' ).
    lo_primitive_property->set_edm_name( 'bedid' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BEDTYPE' ).
    lo_primitive_property->set_edm_name( 'bedtype' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 30 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'LOCATION' ).
    lo_primitive_property->set_edm_name( 'location' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'FLOOR' ).
    lo_primitive_property->set_edm_name( 'floor' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 20 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'WARDNO' ).
    lo_primitive_property->set_edm_name( 'wardno' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'STATUS' ).
    lo_primitive_property->set_edm_name( 'status' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PATIENTID' ).
    lo_primitive_property->set_edm_name( 'patientid' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'REG_ID' ).
    lo_primitive_property->set_edm_name( 'reg_id' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'NAME' ).
    lo_primitive_property->set_edm_name( 'name' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 100 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'AGE' ).
    lo_primitive_property->set_edm_name( 'age' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'GENDER' ).
    lo_primitive_property->set_edm_name( 'gender' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.

    lo_primitive_property = lo_entity_type->get_primitive_property( 'UNDER_DOC' ).
    lo_primitive_property->set_edm_name( 'under_doc' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 50 ) ##NUMBER_OK.

  ENDMETHOD.
ENDCLASS.
