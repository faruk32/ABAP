CLASS lhc_ZHIMS_I_PHAR_IPD_SERV DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 700000000,
               c_max TYPE i VALUE 799999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_phar_ipd_serv RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_phar_ipd_serv RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_ipd_serv.

ENDCLASS.

CLASS lhc_ZHIMS_I_PHAR_IPD_SERV IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zphar_ipd_serv FIELDS MAX( itemno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zphar_ipd_servdt FIELDS MAX( itemno ) INTO @DATA(id_max1).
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

      entity-Itemno = id_max.
*      APPEND CORRESPONDING #( entity )
      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
      TO mapped-zhims_i_phar_ipd_serv.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
