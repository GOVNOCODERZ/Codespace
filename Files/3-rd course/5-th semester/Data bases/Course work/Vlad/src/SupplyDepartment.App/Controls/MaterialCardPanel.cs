using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Выдвижная боковая карточка товара: галерея фото, остаток, реквизиты и 5 последних движений.
/// </summary>
public sealed class MaterialCardPanel : UserControl
{
    private readonly DbConnectionFactory _factory;
    private readonly MovementRepository _movementRepo;
    private readonly MaterialPhotoService _photoService;
    private readonly User _currentUser;
    private readonly bool _canManage;

    private readonly Panel _scrollPanel;
    private readonly FlowLayoutPanel _stack;

    private readonly PictureBox _pictureBox;
    private readonly Button _btnPrevPhoto;
    private readonly Button _btnNextPhoto;
    private readonly Label _lblPhotoIndex;
    private readonly Label _lblPhotoCaption;
    private readonly Button _btnAddPhoto;
    private readonly Button _btnSetPrimary;
    private readonly Button _btnDeletePhoto;

    private readonly Label _lblName;
    private readonly Label _lblSkuCat;
    private readonly Label _lblStatusBadge;
    private readonly Panel _stockBar;
    private readonly Label _lblStockText;

    private readonly Label _lblUnitVal;
    private readonly Label _lblPriceVal;
    private readonly Label _lblValueVal;
    private readonly Label _lblDeficitVal;
    private readonly Label _lblDescVal;
    private readonly Label _lblPhotosCountVal;

    private readonly DataGridView _historyGrid;
    private readonly Label _lblNoHistory;
    private readonly Label _lblHistoryHint;
    private readonly Button _btnEdit;

    private MaterialStockView? _currentMaterial;
    private List<MaterialPhoto> _photos = [];
    private int _photoIndex;
    private string? _placeholderText = "Нет фото";

    public event EventHandler? CloseRequested;
    public event EventHandler? EditRequested;
    public event EventHandler? PhotosChanged;

    public int? CurrentMaterialId => _currentMaterial?.IdMaterial;

    public MaterialCardPanel(DbConnectionFactory factory, User currentUser, MaterialPhotoService photoService)
    {
        _factory = factory;
        _movementRepo = new MovementRepository(factory);
        _photoService = photoService;
        _currentUser = currentUser;
        _canManage = RolePermissions.CanManageMaterials(currentUser.RoleCode);

        BackColor = Color.White;
        BorderStyle = BorderStyle.FixedSingle;
        Font = new Font("Segoe UI", 9f);

        // Шапка
        var headerPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 40,
            BackColor = UiHelper.SecondaryBg,
            Padding = new Padding(12, 6, 8, 6)
        };

        var lblHeader = new Label
        {
            Text = "Карточка товара",
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 10f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate
        };

        var btnClose = new Button
        {
            Text = "✕",
            Dock = DockStyle.Right,
            Width = 28,
            Height = 28,
            FlatStyle = FlatStyle.Flat,
            BackColor = Color.Transparent,
            ForeColor = UiHelper.MutedText,
            Cursor = Cursors.Hand,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold)
        };
        btnClose.FlatAppearance.BorderSize = 0;
        btnClose.FlatAppearance.MouseOverBackColor = Color.FromArgb(226, 232, 240);
        btnClose.Click += (_, _) => CloseRequested?.Invoke(this, EventArgs.Empty);

        headerPanel.Controls.Add(lblHeader);
        headerPanel.Controls.Add(btnClose);

        // Низ (кнопка редактирования)
        var footerPanel = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 48,
            BackColor = UiHelper.CanvasBg,
            Padding = new Padding(12, 8, 12, 8),
            Visible = _canManage
        };

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 150, 32);
        _btnEdit.Dock = DockStyle.Fill;
        _btnEdit.Click += (_, _) => EditRequested?.Invoke(this, EventArgs.Empty);
        footerPanel.Controls.Add(_btnEdit);

        // Прокручиваемое содержимое
        _scrollPanel = new Panel
        {
            Dock = DockStyle.Fill,
            AutoScroll = true,
            BackColor = Color.White,
            Padding = new Padding(12, 10, 12, 10)
        };

        _stack = new FlowLayoutPanel
        {
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            Location = new Point(12, 10),
            Margin = new Padding(0)
        };

        // 1. Галерея фото
        _pictureBox = new PictureBox
        {
            Size = new Size(320, 220),
            SizeMode = PictureBoxSizeMode.Zoom,
            BackColor = UiHelper.SecondaryBg,
            BorderStyle = BorderStyle.FixedSingle,
            Cursor = Cursors.Hand,
            Margin = new Padding(0, 0, 0, 6)
        };
        _pictureBox.Paint += PictureBox_Paint;
        _pictureBox.Click += (_, _) => OpenPhotoViewer();

        var navPanel = new Panel
        {
            Size = new Size(320, 28),
            Margin = new Padding(0, 0, 0, 4)
        };
        _btnPrevPhoto = CreateMiniButton("◀", 34);
        _btnPrevPhoto.Dock = DockStyle.Left;
        _btnPrevPhoto.Click += (_, _) => NavigatePhoto(-1);

        _btnNextPhoto = CreateMiniButton("▶", 34);
        _btnNextPhoto.Dock = DockStyle.Right;
        _btnNextPhoto.Click += (_, _) => NavigatePhoto(1);

        _lblPhotoIndex = new Label
        {
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleCenter,
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8.5f, FontStyle.Bold)
        };
        navPanel.Controls.Add(_lblPhotoIndex);
        navPanel.Controls.Add(_btnPrevPhoto);
        navPanel.Controls.Add(_btnNextPhoto);

        _lblPhotoCaption = new Label
        {
            AutoSize = true,
            MaximumSize = new Size(320, 0),
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8.5f, FontStyle.Italic),
            Margin = new Padding(0, 0, 0, 4),
            Visible = false
        };

        var photoActions = new FlowLayoutPanel
        {
            FlowDirection = FlowDirection.LeftToRight,
            WrapContents = true,
            AutoSize = true,
            MaximumSize = new Size(320, 0),
            Margin = new Padding(0, 0, 0, 8),
            Visible = _canManage
        };
        _btnAddPhoto = CreateMiniButton("Добавить фото…", 112);
        _btnAddPhoto.Margin = new Padding(0, 0, 4, 4);
        _btnAddPhoto.Click += (_, _) => AddPhotos();

        _btnSetPrimary = CreateMiniButton("Сделать главным", 118);
        _btnSetPrimary.Margin = new Padding(0, 0, 4, 4);
        _btnSetPrimary.Click += (_, _) => SetCurrentPhotoPrimary();

        _btnDeletePhoto = CreateMiniButton("Удалить", 74);
        _btnDeletePhoto.ForeColor = UiHelper.DangerRed;
        _btnDeletePhoto.Margin = new Padding(0, 0, 0, 4);
        _btnDeletePhoto.Click += (_, _) => DeleteCurrentPhoto();

        photoActions.Controls.AddRange([_btnAddPhoto, _btnSetPrimary, _btnDeletePhoto]);

        // 2. Основные данные
        _lblName = new Label
        {
            AutoSize = true,
            MaximumSize = new Size(320, 0),
            Font = new Font("Segoe UI", 11f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate,
            Margin = new Padding(0, 2, 0, 2)
        };

        _lblSkuCat = new Label
        {
            AutoSize = true,
            MaximumSize = new Size(320, 0),
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8.75f),
            Margin = new Padding(0, 0, 0, 6)
        };

        _lblStatusBadge = new Label
        {
            AutoSize = true,
            Padding = new Padding(8, 3, 8, 3),
            Font = new Font("Segoe UI", 8.5f, FontStyle.Bold),
            Margin = new Padding(0, 0, 0, 8)
        };

        _stockBar = new Panel
        {
            Size = new Size(320, 12),
            BackColor = UiHelper.SecondaryBg,
            Margin = new Padding(0, 0, 0, 4)
        };
        _stockBar.Paint += StockBar_Paint;

        _lblStockText = new Label
        {
            AutoSize = true,
            MaximumSize = new Size(320, 0),
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 8.75f, FontStyle.Bold),
            Margin = new Padding(0, 0, 0, 10)
        };

        var detailsTable = new TableLayoutPanel
        {
            ColumnCount = 2,
            AutoSize = true,
            Width = 320,
            Margin = new Padding(0, 0, 0, 10)
        };
        detailsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 125));
        detailsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        _lblUnitVal = AddDetailRow(detailsTable, 0, "Ед. изм.:");
        _lblPriceVal = AddDetailRow(detailsTable, 1, "Цена за ед.:");
        _lblValueVal = AddDetailRow(detailsTable, 2, "Стоимость ост.:");
        _lblDeficitVal = AddDetailRow(detailsTable, 3, "Дефицит:");
        _lblDescVal = AddDetailRow(detailsTable, 4, "Описание / ГОСТ:");
        _lblPhotosCountVal = AddDetailRow(detailsTable, 5, "Фото в галерее:");

        // 3. Последние движения
        var lblHistoryTitle = new Label
        {
            Text = "Последние движения",
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate,
            AutoSize = true,
            Margin = new Padding(0, 4, 0, 4)
        };

        _historyGrid = new DataGridView
        {
            Size = new Size(320, 174),
            Margin = new Padding(0, 0, 0, 2)
        };
        UiHelper.ConfigureGrid(_historyGrid);
        _historyGrid.ColumnHeadersHeight = 28;
        _historyGrid.RowTemplate.Height = 26;
        _historyGrid.ScrollBars = ScrollBars.Vertical;
        UiHelper.AddColumn(_historyGrid, nameof(StockMovementFullView.MovementDate), "Дата", 88, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yy HH:mm");
        UiHelper.AddColumn(_historyGrid, nameof(StockMovementFullView.MovementType), "Тип", 58, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_historyGrid, nameof(StockMovementFullView.Quantity), "Кол-во", 64, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_historyGrid, nameof(StockMovementFullView.DocNumber), "Накладная", 100, fill: true);
        _historyGrid.CellFormatting += HistoryGrid_CellFormatting;
        _historyGrid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _historyGrid.Rows[e.RowIndex].DataBoundItem is StockMovementFullView mv)
            {
                InvoiceLauncher.ShowInvoice(this, _factory, mv.DocNumber, mv.MovementType);
            }
        };

        _lblNoHistory = new Label
        {
            Text = "Движений по товару пока нет",
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8.75f, FontStyle.Italic),
            AutoSize = true,
            Margin = new Padding(0, 2, 0, 4),
            Visible = false
        };

        _lblHistoryHint = new Label
        {
            Text = "Двойной клик — открыть накладную",
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8f),
            AutoSize = true,
            Margin = new Padding(0, 0, 0, 6)
        };

        _stack.Controls.AddRange(
        [
            _pictureBox,
            navPanel,
            _lblPhotoCaption,
            photoActions,
            _lblName,
            _lblSkuCat,
            _lblStatusBadge,
            _stockBar,
            _lblStockText,
            detailsTable,
            lblHistoryTitle,
            _historyGrid,
            _lblNoHistory,
            _lblHistoryHint
        ]);

        _scrollPanel.Controls.Add(_stack);
        _scrollPanel.Resize += (_, _) => AdjustContentWidth(navPanel, photoActions, detailsTable);

        Controls.Add(_scrollPanel);
        Controls.Add(footerPanel);
        Controls.Add(headerPanel);

        Disposed += (_, _) => DisposeCurrentImage();

        Clear();
    }

    public void ShowMaterial(MaterialStockView item)
    {
        _currentMaterial = item;

        _lblName.Text = item.MaterialName;
        _lblSkuCat.Text = $"{item.Sku} · {item.CategoryName}";

        if (item.CurrentStock < item.MinStock)
        {
            _lblStatusBadge.Text = "Дефицит";
            _lblStatusBadge.BackColor = UiHelper.DeficitCriticalBack;
            _lblStatusBadge.ForeColor = UiHelper.DeficitCriticalFore;
        }
        else if (item.IsDeficit)
        {
            _lblStatusBadge.Text = "На границе минимума";
            _lblStatusBadge.BackColor = UiHelper.DeficitWarningBack;
            _lblStatusBadge.ForeColor = UiHelper.DeficitWarningFore;
        }
        else
        {
            _lblStatusBadge.Text = "В норме";
            _lblStatusBadge.BackColor = Color.FromArgb(220, 252, 231);
            _lblStatusBadge.ForeColor = Color.FromArgb(22, 101, 52);
        }

        _lblStockText.Text = $"Остаток: {item.CurrentStock:N3} {item.Unit} · мин. {item.MinStock:N3}";
        _stockBar.Invalidate();

        _lblUnitVal.Text = item.Unit;
        _lblPriceVal.Text = $"{item.UnitPrice:N2} руб.";
        _lblValueVal.Text = $"{item.StockValue:N2} руб.";
        _lblDeficitVal.Text = $"{item.DeficitQty:N3} {item.Unit}";
        _lblDescVal.Text = string.IsNullOrWhiteSpace(item.Description) ? "—" : item.Description;

        _btnEdit.Enabled = _canManage;
        _btnAddPhoto.Enabled = _canManage;

        LoadPhotos(item.IdMaterial, keepIndex: false);
        LoadHistory(item.IdMaterial);
    }

    public void Clear()
    {
        _currentMaterial = null;
        _photos = [];
        _photoIndex = 0;
        DisposeCurrentImage();
        _placeholderText = "Выберите товар в таблице";
        _pictureBox.Invalidate();

        _lblPhotoIndex.Text = "0 / 0";
        _lblPhotoCaption.Visible = false;
        _btnPrevPhoto.Enabled = false;
        _btnNextPhoto.Enabled = false;
        _btnAddPhoto.Enabled = false;
        _btnSetPrimary.Enabled = false;
        _btnDeletePhoto.Enabled = false;
        _btnEdit.Enabled = false;

        _lblName.Text = "—";
        _lblSkuCat.Text = string.Empty;
        _lblStatusBadge.Text = "—";
        _lblStatusBadge.BackColor = UiHelper.SecondaryBg;
        _lblStatusBadge.ForeColor = UiHelper.MutedText;
        _lblStockText.Text = string.Empty;
        _stockBar.Invalidate();

        _lblUnitVal.Text = "—";
        _lblPriceVal.Text = "—";
        _lblValueVal.Text = "—";
        _lblDeficitVal.Text = "—";
        _lblDescVal.Text = "—";
        _lblPhotosCountVal.Text = "0";

        _historyGrid.DataSource = null;
        _historyGrid.Visible = false;
        _lblNoHistory.Visible = true;
        _lblHistoryHint.Visible = false;
    }

    private void LoadPhotos(int idMaterial, bool keepIndex)
    {
        try
        {
            var prevId = keepIndex && _photoIndex >= 0 && _photoIndex < _photos.Count
                ? _photos[_photoIndex].IdPhoto
                : (int?)null;

            _photos = _photoService.GetByMaterial(idMaterial);
            _lblPhotosCountVal.Text = _photos.Count.ToString();

            if (prevId.HasValue)
            {
                var found = _photos.FindIndex(p => p.IdPhoto == prevId.Value);
                _photoIndex = found >= 0 ? found : 0;
            }
            else
            {
                _photoIndex = 0;
            }

            RenderCurrentPhoto();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки фотографий товара");
        }
    }

    private void RenderCurrentPhoto()
    {
        DisposeCurrentImage();

        if (_photos.Count == 0)
        {
            _placeholderText = "Нет фото";
            _lblPhotoIndex.Text = "0 / 0";
            _lblPhotoCaption.Visible = false;
            _btnPrevPhoto.Enabled = false;
            _btnNextPhoto.Enabled = false;
            _btnSetPrimary.Enabled = false;
            _btnDeletePhoto.Enabled = false;
            _pictureBox.Invalidate();
            return;
        }

        _photoIndex = Math.Clamp(_photoIndex, 0, _photos.Count - 1);
        var photo = _photos[_photoIndex];

        var bmp = _photoService.Storage.LoadImageSafe(photo.FilePath);
        if (bmp is null)
        {
            _placeholderText = $"Файл не найден:\n{photo.FilePath}";
        }
        else
        {
            _placeholderText = null;
            _pictureBox.Image = bmp;
        }

        _lblPhotoIndex.Text = $"{_photoIndex + 1} / {_photos.Count}" + (photo.IsPrimary ? " · ★ главное" : string.Empty);

        if (!string.IsNullOrWhiteSpace(photo.Caption))
        {
            _lblPhotoCaption.Text = photo.Caption;
            _lblPhotoCaption.Visible = true;
        }
        else
        {
            _lblPhotoCaption.Visible = false;
        }

        _btnPrevPhoto.Enabled = _photos.Count > 1;
        _btnNextPhoto.Enabled = _photos.Count > 1;
        _btnSetPrimary.Enabled = _canManage && !photo.IsPrimary;
        _btnDeletePhoto.Enabled = _canManage;
        _pictureBox.Invalidate();
    }

    private void NavigatePhoto(int delta)
    {
        if (_photos.Count <= 1)
        {
            return;
        }

        _photoIndex = (_photoIndex + delta + _photos.Count) % _photos.Count;
        RenderCurrentPhoto();
    }

    private void OpenPhotoViewer()
    {
        if (_currentMaterial is null || _photos.Count == 0)
        {
            return;
        }

        using var viewer = new PhotoViewerForm(_currentMaterial.Sku, _photos, _photoIndex, _photoService.Storage);
        viewer.ShowDialog(this);
    }

    private void AddPhotos()
    {
        if (_currentMaterial is null)
        {
            return;
        }

        using var dlg = new OpenFileDialog
        {
            Title = $"Добавить фото для {_currentMaterial.Sku}",
            Filter = "Изображения (*.jpg;*.jpeg;*.png;*.bmp;*.gif)|*.jpg;*.jpeg;*.png;*.bmp;*.gif",
            Multiselect = true
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        var errors = new List<string>();
        foreach (var file in dlg.FileNames)
        {
            try
            {
                _photoService.AddPhotoFromFile(_currentMaterial.IdMaterial, file, _currentUser.IdUser);
            }
            catch (Exception ex)
            {
                errors.Add($"{Path.GetFileName(file)}: {DbErrorHelper.FormatException(ex)}");
            }
        }

        if (errors.Count > 0)
        {
            MessageBox.Show(
                this,
                "Часть файлов не удалось загрузить:\n" + string.Join("\n", errors),
                "Загрузка фотографий",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
        }

        LoadPhotos(_currentMaterial.IdMaterial, keepIndex: false);
        PhotosChanged?.Invoke(this, EventArgs.Empty);
    }

    private void SetCurrentPhotoPrimary()
    {
        if (_currentMaterial is null || _photos.Count == 0)
        {
            return;
        }

        var photo = _photos[_photoIndex];
        try
        {
            _photoService.SetPrimary(photo.IdPhoto);
            LoadPhotos(_currentMaterial.IdMaterial, keepIndex: false);
            PhotosChanged?.Invoke(this, EventArgs.Empty);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка смены главного фото");
        }
    }

    private void DeleteCurrentPhoto()
    {
        if (_currentMaterial is null || _photos.Count == 0)
        {
            return;
        }

        var photo = _photos[_photoIndex];
        var confirm = MessageBox.Show(
            this,
            "Удалить выбранную фотографию из галереи и с диска?",
            "Удаление фото",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _photoService.DeletePhoto(photo.IdPhoto);
            LoadPhotos(_currentMaterial.IdMaterial, keepIndex: false);
            PhotosChanged?.Invoke(this, EventArgs.Empty);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления фото");
        }
    }

    private void LoadHistory(int idMaterial)
    {
        try
        {
            var recent = _movementRepo.GetRecentByMaterial(idMaterial, 5);
            if (recent.Count == 0)
            {
                _historyGrid.DataSource = null;
                _historyGrid.Visible = false;
                _lblNoHistory.Visible = true;
                _lblHistoryHint.Visible = false;
            }
            else
            {
                _historyGrid.DataSource = recent;
                _historyGrid.Visible = true;
                _lblNoHistory.Visible = false;
                _lblHistoryHint.Visible = true;
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки истории движений");
        }
    }

    private void AdjustContentWidth(Panel navPanel, FlowLayoutPanel photoActions, TableLayoutPanel detailsTable)
    {
        var width = Math.Max(290, _scrollPanel.ClientSize.Width - 24);
        _pictureBox.Width = width;
        navPanel.Width = width;
        _lblPhotoCaption.MaximumSize = new Size(width, 0);
        photoActions.MaximumSize = new Size(width, 0);
        _lblName.MaximumSize = new Size(width, 0);
        _lblSkuCat.MaximumSize = new Size(width, 0);
        _stockBar.Width = width;
        _lblStockText.MaximumSize = new Size(width, 0);
        detailsTable.Width = width;
        _lblDescVal.MaximumSize = new Size(Math.Max(150, width - 130), 0);
        _historyGrid.Width = width;
    }

    private void PictureBox_Paint(object? sender, PaintEventArgs e)
    {
        if (_pictureBox.Image is not null || string.IsNullOrEmpty(_placeholderText))
        {
            return;
        }

        using var brush = new SolidBrush(UiHelper.MutedText);
        var sf = new StringFormat
        {
            Alignment = StringAlignment.Center,
            LineAlignment = StringAlignment.Center
        };
        e.Graphics.DrawString(_placeholderText, Font, brush, _pictureBox.ClientRectangle, sf);
    }

    private void StockBar_Paint(object? sender, PaintEventArgs e)
    {
        var rect = _stockBar.ClientRectangle;
        if (rect.Width <= 0 || rect.Height <= 0)
        {
            return;
        }

        using (var bg = new SolidBrush(UiHelper.SecondaryBg))
        {
            e.Graphics.FillRectangle(bg, rect);
        }

        if (_currentMaterial is null)
        {
            return;
        }

        var min = _currentMaterial.MinStock;
        var cur = _currentMaterial.CurrentStock;
        double ratio = min <= 0m
            ? 1.0
            : Math.Clamp((double)(cur / (2m * min)), 0.0, 1.0);

        Color fillColor = cur < min
            ? UiHelper.DangerRed
            : _currentMaterial.IsDeficit
                ? UiHelper.WarningAmber
                : UiHelper.SuccessGreen;

        var fillWidth = (int)Math.Round(rect.Width * ratio);
        if (fillWidth > 0)
        {
            using var fill = new SolidBrush(fillColor);
            e.Graphics.FillRectangle(fill, new Rectangle(0, 0, fillWidth, rect.Height));
        }

        // Отметка минимума на 50%
        if (min > 0m)
        {
            var markX = rect.Width / 2;
            using var pen = new Pen(UiHelper.DarkSlate, 2f);
            e.Graphics.DrawLine(pen, markX, 0, markX, rect.Height);
        }
    }

    private void HistoryGrid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_historyGrid.Columns[e.ColumnIndex].DataPropertyName == nameof(StockMovementFullView.MovementType) &&
            _historyGrid.Rows[e.RowIndex].DataBoundItem is StockMovementFullView mv)
        {
            UiHelper.ApplyStatusCellStyle(e.CellStyle, mv.MovementType);
        }
    }

    private void DisposeCurrentImage()
    {
        var old = _pictureBox.Image;
        _pictureBox.Image = null;
        old?.Dispose();
    }

    private static Label AddDetailRow(TableLayoutPanel table, int rowIndex, string labelText)
    {
        table.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        var lblKey = new Label
        {
            Text = labelText,
            AutoSize = true,
            ForeColor = UiHelper.MutedText,
            Margin = new Padding(0, 2, 6, 3)
        };
        var lblVal = new Label
        {
            Text = "—",
            AutoSize = true,
            MaximumSize = new Size(190, 0),
            ForeColor = UiHelper.DarkSlate,
            Margin = new Padding(0, 2, 0, 3)
        };
        table.Controls.Add(lblKey, 0, rowIndex);
        table.Controls.Add(lblVal, 1, rowIndex);
        return lblVal;
    }

    private static Button CreateMiniButton(string text, int width)
    {
        var btn = new Button
        {
            Text = text,
            Size = new Size(width, 26),
            FlatStyle = FlatStyle.Flat,
            BackColor = UiHelper.SecondaryBg,
            ForeColor = UiHelper.DarkSlate,
            Cursor = Cursors.Hand,
            Font = new Font("Segoe UI", 8.25f)
        };
        btn.FlatAppearance.BorderColor = Color.FromArgb(203, 213, 225);
        btn.FlatAppearance.BorderSize = 1;
        return btn;
    }
}
