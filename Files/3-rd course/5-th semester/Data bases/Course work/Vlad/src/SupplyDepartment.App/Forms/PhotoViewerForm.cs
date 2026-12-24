using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Полноразмерный просмотрщик фотографий галереи материала с навигацией ← / → и Esc.
/// </summary>
public sealed class PhotoViewerForm : Form
{
    private readonly string _sku;
    private readonly IReadOnlyList<MaterialPhoto> _photos;
    private readonly PhotoStorageService _storage;
    private int _currentIndex;

    private readonly PictureBox _pictureBox;
    private readonly Button _btnPrev;
    private readonly Button _btnNext;
    private readonly Label _lblInfo;
    private readonly Label _lblCaption;

    public PhotoViewerForm(
        string sku,
        IReadOnlyList<MaterialPhoto> photos,
        int startIndex,
        PhotoStorageService storage)
    {
        _sku = sku;
        _photos = photos;
        _storage = storage;
        _currentIndex = photos.Count > 0 ? Math.Clamp(startIndex, 0, photos.Count - 1) : 0;

        Size = new Size(900, 700);
        MinimumSize = new Size(520, 420);
        StartPosition = FormStartPosition.CenterParent;
        BackColor = Color.FromArgb(15, 23, 42);
        ForeColor = Color.White;
        Font = new Font("Segoe UI", 9.5f);
        KeyPreview = true;

        var bottomBar = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 56,
            BackColor = Color.FromArgb(30, 41, 59),
            Padding = new Padding(12, 8, 12, 8)
        };

        _btnPrev = CreateNavButton("◀");
        _btnPrev.Dock = DockStyle.Left;
        _btnPrev.Click += (_, _) => Navigate(-1);

        _btnNext = CreateNavButton("▶");
        _btnNext.Dock = DockStyle.Right;
        _btnNext.Click += (_, _) => Navigate(1);

        var infoPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(12, 0, 12, 0) };
        _lblInfo = new Label
        {
            Dock = DockStyle.Top,
            Height = 20,
            TextAlign = ContentAlignment.MiddleCenter,
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold)
        };
        _lblCaption = new Label
        {
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleCenter,
            ForeColor = Color.FromArgb(203, 213, 225),
            Font = new Font("Segoe UI", 8.75f),
            AutoEllipsis = true
        };
        infoPanel.Controls.Add(_lblCaption);
        infoPanel.Controls.Add(_lblInfo);

        bottomBar.Controls.Add(infoPanel);
        bottomBar.Controls.Add(_btnPrev);
        bottomBar.Controls.Add(_btnNext);

        _pictureBox = new PictureBox
        {
            Dock = DockStyle.Fill,
            SizeMode = PictureBoxSizeMode.Zoom,
            BackColor = Color.FromArgb(15, 23, 42)
        };

        Controls.Add(_pictureBox);
        Controls.Add(bottomBar);

        KeyDown += (_, e) =>
        {
            switch (e.KeyCode)
            {
                case Keys.Left:
                    Navigate(-1);
                    e.Handled = true;
                    break;
                case Keys.Right:
                    Navigate(1);
                    e.Handled = true;
                    break;
                case Keys.Escape:
                    Close();
                    e.Handled = true;
                    break;
            }
        };

        FormClosed += (_, _) => DisposeCurrentImage();

        ShowCurrentPhoto();
    }

    private void Navigate(int delta)
    {
        if (_photos.Count <= 1)
        {
            return;
        }

        _currentIndex = (_currentIndex + delta + _photos.Count) % _photos.Count;
        ShowCurrentPhoto();
    }

    private void ShowCurrentPhoto()
    {
        DisposeCurrentImage();

        if (_photos.Count == 0)
        {
            Text = $"{_sku} — нет фото";
            _lblInfo.Text = "Нет фотографий";
            _lblCaption.Text = string.Empty;
            _btnPrev.Enabled = false;
            _btnNext.Enabled = false;
            return;
        }

        var photo = _photos[_currentIndex];
        Text = $"{_sku} — фото {_currentIndex + 1} из {_photos.Count}";
        _lblInfo.Text = $"{_currentIndex + 1} / {_photos.Count}" + (photo.IsPrimary ? " · ★ главное" : string.Empty);

        var metaParts = new List<string>();
        if (!string.IsNullOrWhiteSpace(photo.Caption)) metaParts.Add(photo.Caption);
        if (!string.IsNullOrWhiteSpace(photo.OriginalName)) metaParts.Add(photo.OriginalName);
        if (photo.WidthPx.HasValue && photo.HeightPx.HasValue) metaParts.Add($"{photo.WidthPx}×{photo.HeightPx} px");
        _lblCaption.Text = string.Join("  ·  ", metaParts);

        _btnPrev.Enabled = _photos.Count > 1;
        _btnNext.Enabled = _photos.Count > 1;

        var bmp = _storage.LoadImageSafe(photo.FilePath);
        _pictureBox.Image = bmp;
    }

    private void DisposeCurrentImage()
    {
        var old = _pictureBox.Image;
        _pictureBox.Image = null;
        old?.Dispose();
    }

    private static Button CreateNavButton(string text)
    {
        var btn = new Button
        {
            Text = text,
            Width = 52,
            FlatStyle = FlatStyle.Flat,
            BackColor = Color.FromArgb(51, 65, 85),
            ForeColor = Color.White,
            Cursor = Cursors.Hand,
            Font = new Font("Segoe UI", 11f, FontStyle.Bold)
        };
        btn.FlatAppearance.BorderSize = 0;
        return btn;
    }
}
