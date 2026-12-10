object DataModule2: TDataModule2
  Height = 939
  Width = 1174
  object ADOConnection1: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=MSDASQL.1;Persist Security Info=False;Extended Properti' +
      'es="CHARSET=utf8mb4;COLUMN_SIZE_S32=1;DATABASE=goodsmanager;DB=g' +
      'oodsmanager;DRIVER=MySQL ODBC 8.0 Unicode Driver;NO_SCHEMA=1;POR' +
      'T=3306;PREFETCH=;SERVER=localhost;UID=root;USER=root"'
    Left = 152
    Top = 128
  end
  object T_goods_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    BeforePost = T_goods_catalogBeforePost
    AfterPost = T_goods_catalogAfterPost
    AfterDelete = T_goods_catalogAfterDelete
    TableName = 'goods_catalog'
    Left = 320
    Top = 112
    object T_goods_cataloggcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object T_goods_catalogIDtg: TIntegerField
      FieldName = 'IDtg'
    end
    object T_goods_cataloggcCost: TBCDField
      FieldName = 'gcCost'
      OnSetText = T_goods_cataloggcCostSetText
      Precision = 10
      Size = 2
    end
    object T_goods_catalogIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object T_goods_cataloggcDescription: TWideStringField
      FieldName = 'gcDescription'
      Size = 255
    end
    object T_goods_cataloggcPhoto: TBlobField
      FieldName = 'gcPhoto'
    end
  end
  object T_type_goods: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'type_goods'
    Left = 320
    Top = 192
  end
  object T_suppliers_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'suppliers_catalog'
    Left = 320
    Top = 272
    object T_suppliers_catalogscName: TWideStringField
      FieldName = 'scName'
      OnGetText = T_suppliers_catalogscNameGetText
      Size = 50
    end
    object T_suppliers_catalogscPhone: TWideStringField
      FieldName = 'scPhone'
      EditMask = '!\+7-000-000-0000;0;_'
      Size = 15
    end
    object T_suppliers_catalogscEmail: TWideStringField
      FieldName = 'scEmail'
      OnValidate = T_suppliers_catalogscEmailValidate
      Size = 50
    end
    object T_suppliers_catalogIDsc: TAutoIncField
      FieldName = 'IDsc'
      ReadOnly = True
    end
    object T_suppliers_catalogscAddress: TWideStringField
      FieldName = 'scAddress'
      Size = 100
    end
  end
  object T_operations: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterPost = T_operationsAfterPost
    AfterDelete = T_operationsAfterDelete
    TableName = 'operations'
    Left = 320
    Top = 352
    object T_operationsIDoperation: TAutoIncField
      FieldName = 'IDoperation'
      ReadOnly = True
    end
    object T_operationsoDateTime: TDateTimeField
      FieldName = 'oDateTime'
    end
    object T_operationsoIsSale: TSmallintField
      FieldName = 'oIsSale'
    end
    object T_operationsIDsc: TIntegerField
      FieldName = 'IDsc'
    end
  end
  object T_op_goods_list: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    BeforePost = T_op_goods_listBeforePost
    AfterPost = T_op_goods_listAfterPost
    AfterDelete = T_op_goods_listAfterDelete
    IndexFieldNames = 'IDoperation'
    MasterFields = 'IDoperation'
    MasterSource = DS_T_operations
    TableName = 'op_goods_list'
    Left = 320
    Top = 432
    object T_op_goods_listIDoperation: TIntegerField
      FieldName = 'IDoperation'
    end
    object T_op_goods_listIDgc: TIntegerField
      FieldName = 'IDgc'
    end
    object T_op_goods_listocCount: TIntegerField
      FieldName = 'ocCount'
      OnChange = T_op_goods_listocCountChange
    end
  end
  object T_storage: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'storage'
    Left = 320
    Top = 512
  end
  object Q_v_goods_catalog: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_goods_catalogAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_goods_catalog')
    Left = 832
    Top = 144
    object Q_v_goods_catalogIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object Q_v_goods_cataloggcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object Q_v_goods_catalogtgName: TWideStringField
      FieldName = 'tgName'
      Size = 50
    end
    object Q_v_goods_cataloggcDescription: TWideStringField
      FieldName = 'gcDescription'
      Size = 255
    end
    object Q_v_goods_cataloggcPhoto: TBlobField
      FieldName = 'gcPhoto'
    end
    object Q_v_goods_cataloggcCost: TBCDField
      FieldName = 'gcCost'
      Precision = 10
      Size = 2
    end
  end
  object Q_v_goods_operations: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_goods_operations')
    Left = 832
    Top = 232
    object Q_v_goods_operationsIDoperation: TAutoIncField
      FieldName = 'IDoperation'
      ReadOnly = True
    end
    object Q_v_goods_operationsoDateTime: TDateTimeField
      FieldName = 'oDateTime'
    end
    object Q_v_goods_operationsoIsSale: TSmallintField
      FieldName = 'oIsSale'
    end
    object Q_v_goods_operationsopType: TWideStringField
      FieldName = 'opType'
      Size = 8
    end
    object Q_v_goods_operationsscName: TWideStringField
      FieldName = 'scName'
      Size = 50
    end
    object Q_v_goods_operationsoFullCost: TFMTBCDField
      FieldName = 'oFullCost'
      Precision = 42
      Size = 2
    end
  end
  object Q_v_storage: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_storage')
    Left = 832
    Top = 328
  end
  object DS_T_goods_catalog: TDataSource
    DataSet = T_goods_catalog
    Left = 484
    Top = 132
  end
  object DS_T_type_goods: TDataSource
    DataSet = T_type_goods
    Left = 464
    Top = 216
  end
  object DS_T_suppliers_catalog: TDataSource
    DataSet = T_suppliers_catalog
    Left = 472
    Top = 312
  end
  object DS_T_operations: TDataSource
    DataSet = T_operations
    Left = 464
    Top = 392
  end
  object DS_T_op_goods_list: TDataSource
    DataSet = T_op_goods_list
    Left = 472
    Top = 472
  end
  object DS_T_storage: TDataSource
    DataSet = T_storage
    Left = 472
    Top = 552
  end
  object DS_Q_v_storage: TDataSource
    DataSet = Q_v_storage
    Left = 952
    Top = 320
  end
  object DS_Q_v_goods_operations: TDataSource
    DataSet = Q_v_goods_operations
    Left = 968
    Top = 232
  end
  object DS_Q_v_goods_catalog: TDataSource
    DataSet = Q_v_goods_catalog
    Left = 960
    Top = 144
  end
  object DS_Q_v_operation_goods_list: TDataSource
    DataSet = Q_v_operation_goods_list
    Left = 952
    Top = 464
  end
  object DS_Q_v_operations_fullcost: TDataSource
    DataSet = Q_v_operations_fullcost
    Left = 960
    Top = 552
  end
  object DS_Q_v_selector_goods: TDataSource
    DataSet = Q_v_selector_goods
    Left = 944
    Top = 640
  end
  object Q_v_operation_goods_list: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_operation_goods_listAfterScroll
    DataSource = DS_Q_v_goods_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        NumericScale = 96
        Precision = 255
        Value = 3
      end>
    SQL.Strings = (
      'SELECT *'
      'FROM view_operation_goods_list'
      'WHERE view_operation_goods_list.IDoperation = :IDoperation')
    Left = 768
    Top = 456
    object Q_v_operation_goods_listIDgc: TIntegerField
      FieldName = 'IDgc'
    end
    object Q_v_operation_goods_listocCount: TIntegerField
      FieldName = 'ocCount'
    end
    object Q_v_operation_goods_listIDoperation: TIntegerField
      FieldName = 'IDoperation'
    end
    object Q_v_operation_goods_listgcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object Q_v_operation_goods_listtgName: TWideStringField
      FieldName = 'tgName'
      Size = 50
    end
    object Q_v_operation_goods_listogcFCost: TFMTBCDField
      FieldName = 'ogcFCost'
      Precision = 20
      Size = 2
    end
    object Q_v_operation_goods_listgcCost: TBCDField
      FieldName = 'gcCost'
      Precision = 10
      Size = 2
    end
  end
  object Q_v_operations_fullcost: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    DataSource = DS_T_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        NumericScale = 96
        Precision = 255
        Value = 1
      end>
    SQL.Strings = (
      'SELECT *'
      'FROM view_operations_fullcost'
      'WHERE view_operations_fullcost.IDoperation = :IDoperation')
    Left = 776
    Top = 560
  end
  object Q_v_selector_goods: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    DataSource = DS_T_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        NumericScale = 96
        Precision = 255
        Value = 1
      end
      item
        Name = 'IDgcSelected'
        Attributes = [paNullable]
        DataType = ftString
        NumericScale = 96
        Precision = 255
        Size = 255
        Value = '1'
      end>
    SQL.Strings = (
      'SELECT IDgc, sNameCost, sCount'
      'FROM view_selector_goods'
      'WHERE view_selector_goods.IDgc NOT IN'
      '  (SELECT IDgc FROM view_operation_goods_list'
      '   WHERE view_operation_goods_list.IDoperation = :IDoperation)'
      'or view_selector_goods.IDgc = :IDgcSelected')
    Left = 768
    Top = 656
    object Q_v_selector_goodsIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object Q_v_selector_goodssNameCost: TWideStringField
      FieldName = 'sNameCost'
      Size = 120
    end
    object Q_v_selector_goodssCount: TIntegerField
      FieldName = 'sCount'
      DisplayFormat = '"('#1044#1086#1089#1090#1091#1087#1085#1086' '#1085#1072' '#1089#1082#1083#1072#1076#1077':" 0 "'#1096#1090'.)"'
    end
  end
  object Q_avg_cost_by_type: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT'
      '  view_goods_catalog.tgName,'
      '  AVG(view_goods_catalog.gcCost) AS avgCost'
      'FROM view_goods_catalog'
      'GROUP BY view_goods_catalog.tgName')
    Left = 72
    Top = 704
  end
  object Q_sales_by_days: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT'
      '  CAST(view_goods_operations.oDateTime AS date) AS oSaleDate,'
      '  SUM(view_goods_operations.oFullCost) AS oDayCost'
      'FROM view_goods_operations'
      'WHERE view_goods_operations.oIsSale = 1'
      'GROUP BY oSaleDate')
    Left = 184
    Top = 704
  end
  object Q_storage_count: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_storage')
    Left = 288
    Top = 704
  end
  object frxDBDataset1: TfrxDBDataset
    UserName = 'frxDBDataset1'
    CloseDataSource = False
    DataSet = Q_v_goods_catalog
    BCDToCurrency = False
    DataSetOptions = []
    Left = 400
    Top = 608
    FieldDefs = <
      item
        FieldName = 'IDgc'
      end
      item
        FieldName = 'gcName'
        FieldType = fftString
        Size = 100
      end
      item
        FieldName = 'tgName'
        FieldType = fftString
        Size = 50
      end
      item
        FieldName = 'gcDescription'
        FieldType = fftString
        Size = 255
      end
      item
        FieldName = 'gcPhoto'
      end
      item
        FieldName = 'gcCost'
      end>
  end
  object frxReport1: TfrxReport
    Version = '2027.1.0'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick, pbCopy, pbSelection, pbWatermarks]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 46365.871941388900000000
    ReportOptions.LastChange = 46366.437559675930000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      ''
      'begin'
      ''
      'end.')
    Left = 472
    Top = 608
    Datasets = <
      item
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
      end>
    Variables = <>
    Style = <>
    Watermarks = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 210.000000000000000000
      PaperHeight = 297.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      Frame.Typ = []
      MirrorMode = []
      object ReportTitle1: TfrxReportTitle
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
        object Memo2: TfrxMemoView
          AllowVectorExport = True
          Left = 30.236240000000000000
          Width = 393.071120000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1057#1087#1080#1089#1086#1082' '#1090#1086#1074#1072#1088#1086#1074)
          ParentFont = False
        end
      end
      object MasterData1: TfrxMasterData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 102.047310000000000000
        Width = 718.110700000000000000
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        RowCount = 0
        object MemofrxDBDataset1gcCost: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 30.236240000000000000
          Top = 3.779530000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcCost'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."gcCost"]')
          ParentFont = False
        end
        object MemofrxDBDataset1tgName: TfrxMemoView
          IndexTag = 2
          AllowVectorExport = True
          Left = 109.606370000000000000
          Top = 3.779530000000000000
          Width = 158.740260000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'tgName'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."tgName"]')
          ParentFont = False
        end
        object MemofrxDBDataset1gcName: TfrxMemoView
          IndexTag = 3
          AllowVectorExport = True
          Left = 268.346630000000000000
          Top = 3.779530000000000000
          Width = 154.960730000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcName'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."gcName"]')
          ParentFont = False
        end
      end
      object PageFooter1: TfrxPageFooter
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 185.196970000000000000
        Width = 718.110700000000000000
        object Memo1: TfrxMemoView
          AllowVectorExport = True
          Left = 642.520100000000000000
          Width = 75.590600000000000000
          Height = 18.897650000000000000
          Frame.Typ = []
          HAlign = haRight
          Memo.UTF8W = (
            '[Page#]')
        end
      end
    end
  end
  object frxReport2: TfrxReport
    Version = '2027.1.0'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick, pbCopy, pbSelection, pbWatermarks]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 46365.873818854200000000
    ReportOptions.LastChange = 46365.885723229200000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      ''
      'begin'
      ''
      'end.')
    Left = 472
    Top = 656
    Datasets = <
      item
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
      end>
    Variables = <>
    Style = <>
    Watermarks = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 210.000000000000000000
      PaperHeight = 297.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      Columns = 2
      ColumnWidth = 95.000000000000000000
      ColumnPositions.Strings = (
        '0'
        '95')
      Frame.Typ = []
      MirrorMode = []
      object MasterData1: TfrxMasterData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 98.267780000000000000
        Top = 18.897650000000000000
        Width = 359.055350000000000000
        Child = frxReport2.Child1
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        KeepChild = True
        RowCount = 0
        Stretched = True
        object MemofrxDBDataset1gcDescription: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 113.385900000000000000
          Top = 41.574830000000000000
          Width = 207.874150000000000000
          Height = 18.897650000000000000
          StretchMode = smActualHeight
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcDescription'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."gcDescription"]')
          ParentFont = False
        end
        object MemofrxDBDataset1gcName: TfrxMemoView
          IndexTag = 2
          AllowVectorExport = True
          Left = 113.385900000000000000
          Top = 22.677180000000000000
          Width = 207.874150000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcName'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."gcName"]')
          ParentFont = False
        end
        object MemofrxDBDataset1IDgc: TfrxMemoView
          IndexTag = 3
          AllowVectorExport = True
          Left = 113.385900000000000000
          Top = 3.779530000000000000
          Width = 207.874150000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'IDgc'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."IDgc"]')
          ParentFont = False
        end
        object Memo2: TfrxMemoView
          AllowVectorExport = True
          Left = 18.897650000000000000
          Top = 3.779530000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1040#1088#1090#1080#1082#1091#1083':')
          ParentFont = False
        end
        object Memo3: TfrxMemoView
          AllowVectorExport = True
          Left = 18.897650000000000000
          Top = 22.677180000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1058#1086#1074#1072#1088':')
          ParentFont = False
        end
        object Memo4: TfrxMemoView
          AllowVectorExport = True
          Left = 18.897650000000000000
          Top = 41.574830000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1054#1087#1080#1089#1072#1085#1080#1077':')
          ParentFont = False
        end
      end
      object Child1: TfrxChild
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 139.842610000000000000
        Width = 359.055350000000000000
        ToNRows = 0
        ToNRowsMode = rmCount
        object MemofrxDBDataset1gcCost: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 113.385900000000000000
          Width = 207.874150000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcCost'
          DataSet = frxDBDataset1
          DataSetName = 'frxDBDataset1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset1."gcCost"]')
          ParentFont = False
        end
        object Memo1: TfrxMemoView
          AllowVectorExport = True
          Left = 18.897650000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1057#1090#1086#1080#1084#1086#1089#1090#1100)
          ParentFont = False
        end
      end
    end
  end
  object op_master: TfrxDBDataset
    UserName = 'op_master'
    CloseDataSource = False
    DataSet = Q_v_goods_operations
    BCDToCurrency = False
    DataSetOptions = []
    Left = 400
    Top = 704
    FieldDefs = <
      item
        FieldName = 'IDoperation'
      end
      item
        FieldName = 'oDateTime'
        FieldType = fftDateTime
      end
      item
        FieldName = 'oIsSale'
      end
      item
        FieldName = 'opType'
        FieldType = fftString
      end
      item
        FieldName = 'scName'
        FieldType = fftString
        Size = 50
      end
      item
        FieldName = 'oFullCost'
      end>
  end
  object op_detail: TfrxDBDataset
    UserName = 'op_detail'
    CloseDataSource = False
    DataSet = Q_v_operation_goods_list
    BCDToCurrency = False
    DataSetOptions = []
    Left = 488
    Top = 704
    FieldDefs = <
      item
        FieldName = 'IDgc'
      end
      item
        FieldName = 'ocCount'
      end
      item
        FieldName = 'IDoperation'
      end
      item
        FieldName = 'gcName'
        FieldType = fftString
        Size = 100
      end
      item
        FieldName = 'tgName'
        FieldType = fftString
        Size = 50
      end
      item
        FieldName = 'ogcFCost'
      end
      item
        FieldName = 'gcCost'
      end>
  end
  object frxReport3: TfrxReport
    Version = '2027.1.0'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick, pbCopy, pbSelection, pbWatermarks]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 46365.888573588000000000
    ReportOptions.LastChange = 46365.893249108800000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      ''
      'begin'
      ''
      'end.')
    Left = 560
    Top = 704
    Datasets = <
      item
        DataSet = op_master
        DataSetName = 'op_master'
      end
      item
        DataSet = op_detail
        DataSetName = 'op_detail'
      end>
    Variables = <>
    Style = <>
    Watermarks = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 210.000000000000000000
      PaperHeight = 297.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      Frame.Typ = []
      MirrorMode = []
      object ReportTitle1: TfrxReportTitle
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
        object Memo2: TfrxMemoView
          AllowVectorExport = True
          Left = 7.559060000000000000
          Width = 532.913730000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Frame.Typ = []
          Memo.UTF8W = (
            #1057#1074#1077#1076#1077#1085#1080#1103' '#1086#1073' '#1086#1087#1077#1088#1072#1094#1080#1103#1093)
        end
      end
      object MasterData1: TfrxMasterData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 102.047310000000000000
        Width = 718.110700000000000000
        DataSet = op_master
        DataSetName = 'op_master'
        RowCount = 0
        object Memo3: TfrxMemoView
          AllowVectorExport = True
          Left = 7.559060000000000000
          Top = 3.779530000000000000
          Width = 132.283550000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1042#1088#1077#1084#1103' '#1086#1087#1077#1088#1072#1094#1080#1080':')
          ParentFont = False
        end
        object Memoop_masteroDateTime: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 139.842610000000000000
          Top = 3.779530000000000000
          Width = 154.960730000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'oDateTime'
          DataSet = op_master
          DataSetName = 'op_master'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_master."oDateTime"]')
          ParentFont = False
        end
        object Memo4: TfrxMemoView
          AllowVectorExport = True
          Left = 294.803340000000000000
          Top = 3.779530000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1058#1080#1087' '#1086#1087#1077#1088#1072#1094#1080#1080':')
          ParentFont = False
        end
        object Memoop_masteropType: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 389.291590000000000000
          Top = 3.779530000000000000
          Width = 143.622140000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'opType'
          DataSet = op_master
          DataSetName = 'op_master'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_master."opType"]')
          ParentFont = False
        end
      end
      object PageFooter1: TfrxPageFooter
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 230.551330000000000000
        Width = 718.110700000000000000
        object Memo1: TfrxMemoView
          AllowVectorExport = True
          Left = 642.520100000000000000
          Width = 75.590600000000000000
          Height = 18.897650000000000000
          Frame.Typ = []
          HAlign = haRight
          Memo.UTF8W = (
            '[Page#]')
        end
      end
      object DetailData1: TfrxDetailData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 147.401670000000000000
        Width = 718.110700000000000000
        DataSet = op_detail
        DataSetName = 'op_detail'
        RowCount = 0
        object Memoop_detailogcFCost: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 325.039580000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'ogcFCost'
          DataSet = op_detail
          DataSetName = 'op_detail'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_detail."ogcFCost"]')
          ParentFont = False
        end
        object Memoop_detailgcCost: TfrxMemoView
          IndexTag = 2
          AllowVectorExport = True
          Left = 245.669450000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcCost'
          DataSet = op_detail
          DataSetName = 'op_detail'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_detail."gcCost"]')
          ParentFont = False
        end
        object Memoop_detailocCount: TfrxMemoView
          IndexTag = 3
          AllowVectorExport = True
          Left = 166.299320000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'ocCount'
          DataSet = op_detail
          DataSetName = 'op_detail'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_detail."ocCount"]')
          ParentFont = False
        end
        object Memoop_detailtgName: TfrxMemoView
          IndexTag = 5
          AllowVectorExport = True
          Left = 7.559060000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'tgName'
          DataSet = op_detail
          DataSetName = 'op_detail'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_detail."tgName"]')
          ParentFont = False
        end
        object Memoop_detailgcName: TfrxMemoView
          IndexTag = 4
          AllowVectorExport = True
          Left = 86.929190000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcName'
          DataSet = op_detail
          DataSetName = 'op_detail'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[op_detail."gcName"]')
          ParentFont = False
        end
      end
    end
  end
  object frxDBDataset2: TfrxDBDataset
    UserName = 'frxDBDataset2'
    CloseDataSource = False
    DataSet = Q_v_storage
    BCDToCurrency = False
    DataSetOptions = []
    Left = 400
    Top = 760
    FieldDefs = <
      item
        FieldName = 'IDstorage'
      end
      item
        FieldName = 'IDgc'
      end
      item
        FieldName = 'sCount'
      end
      item
        FieldName = 'gcName'
        FieldType = fftString
        Size = 100
      end
      item
        FieldName = 'IDtg'
      end
      item
        FieldName = 'tgName'
        FieldType = fftString
        Size = 50
      end>
  end
  object frxReport4: TfrxReport
    Version = '2027.1.0'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick, pbCopy, pbSelection, pbWatermarks]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 46365.895187858800000000
    ReportOptions.LastChange = 46365.920026377300000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      ''
      'begin'
      ''
      'end.')
    Left = 488
    Top = 760
    Datasets = <
      item
        DataSet = frxDBDataset2
        DataSetName = 'frxDBDataset2'
      end>
    Variables = <>
    Style = <>
    Watermarks = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 210.000000000000000000
      PaperHeight = 297.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      Frame.Typ = []
      MirrorMode = []
      object ReportTitle1: TfrxReportTitle
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
      end
      object MasterData1: TfrxMasterData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 147.401670000000000000
        Width = 718.110700000000000000
        DataSet = frxDBDataset2
        DataSetName = 'frxDBDataset2'
        KeepTogether = True
        RowCount = 0
        object MemofrxDBDataset2sCount: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 162.519790000000000000
          Width = 143.622140000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'sCount'
          DataSet = frxDBDataset2
          DataSetName = 'frxDBDataset2'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Highlight.Font.Charset = DEFAULT_CHARSET
          Highlight.Font.Color = clRed
          Highlight.Font.Height = -13
          Highlight.Font.Name = 'Arial'
          Highlight.Font.Style = []
          Highlight.Condition = '<frxDBDataset2."sCount"> < 6'
          Highlight.FillType = ftBrush
          Highlight.Fill.BackColor = 13408511
          Highlight.Frame.Typ = []
          Memo.UTF8W = (
            '[frxDBDataset2."sCount"]')
          ParentFont = False
        end
        object MemofrxDBDataset2gcName: TfrxMemoView
          IndexTag = 2
          AllowVectorExport = True
          Left = 7.559060000000000000
          Width = 154.960730000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'gcName'
          DataSet = frxDBDataset2
          DataSetName = 'frxDBDataset2'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Highlight.Font.Charset = DEFAULT_CHARSET
          Highlight.Font.Color = clRed
          Highlight.Font.Height = -13
          Highlight.Font.Name = 'Arial'
          Highlight.Font.Style = []
          Highlight.Condition = '<frxDBDataset2."sCount"> < 6'
          Highlight.FillType = ftBrush
          Highlight.Fill.BackColor = 13408511
          Highlight.Frame.Typ = []
          Memo.UTF8W = (
            '[frxDBDataset2."gcName"]')
          ParentFont = False
        end
      end
      object PageFooter1: TfrxPageFooter
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 275.905690000000000000
        Width = 718.110700000000000000
        object Memo1: TfrxMemoView
          AllowVectorExport = True
          Left = 642.520100000000000000
          Width = 75.590600000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Frame.Typ = []
          HAlign = haRight
          Memo.UTF8W = (
            '[Page#]')
        end
      end
      object GroupHeader1: TfrxGroupHeader
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 102.047310000000000000
        Width = 718.110700000000000000
        KeepWithData = False
        Condition = 'frxDBDataset2."tgName"'
        ReprintOnNewPage = True
        object MemofrxDBDataset2tgName: TfrxMemoView
          IndexTag = 1
          AllowVectorExport = True
          Left = 7.559060000000000000
          Width = 298.582870000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          DataField = 'tgName'
          DataSet = frxDBDataset2
          DataSetName = 'frxDBDataset2'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            '[frxDBDataset2."tgName"]')
          ParentFont = False
        end
      end
      object GroupFooter1: TfrxGroupFooter
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 192.756030000000000000
        Width = 718.110700000000000000
        KeepWithData = True
        object Memo2: TfrxMemoView
          AllowVectorExport = True
          Left = 7.559060000000000000
          Top = 3.779530000000000000
          Width = 298.582870000000000000
          Height = 18.897650000000000000
          ContentScaleOptions.Constraints.MaxIterationValue = 0
          ContentScaleOptions.Constraints.MinIterationValue = 0
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = [ftLeft, ftRight, ftTop, ftBottom]
          Memo.UTF8W = (
            #1042#1089#1077#1075#1086': [SUM(<frxDBDataset2."sCount">,MasterData1)] '#1077#1076'.')
          ParentFont = False
        end
      end
    end
  end
end
