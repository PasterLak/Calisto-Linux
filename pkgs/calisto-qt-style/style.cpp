// Стиль Qt для Calisto: Fusion с закруглёнными полупрозрачными меню.
// В pcmanfm-qt пункт «Настройки рабочего стола» открывает окно calisto-desk.
#include <QAction>
#include <QCoreApplication>
#include <QMenu>
#include <QPainter>
#include <QPainterPath>
#include <QProcess>
#include <QProxyStyle>
#include <QStandardPaths>
#include <QStyleFactory>
#include <QStyleOptionMenuItem>
#include <QStylePlugin>

namespace {
constexpr int Radius = 14, ItemRadius = 9, Pad = 6, ItemHeight = 32, IconSize = 18, Side = 12, Gap = 11, Arrow = 22;

QColor alpha(QColor c, int a) { c.setAlpha(a); return c; }

class CalistoStyle : public QProxyStyle {
public:
    CalistoStyle() : QProxyStyle(QStyleFactory::create(QStringLiteral("Fusion"))) {}

    using QProxyStyle::polish;
    void polish(QWidget *w) override {
        QProxyStyle::polish(w);
        auto *menu = qobject_cast<QMenu *>(w);
        if (!menu) return;
        menu->setAttribute(Qt::WA_TranslucentBackground);
        if (QCoreApplication::applicationFilePath().endsWith(QLatin1String("/pcmanfm-qt"))) redirectSettings(menu);
    }

    int pixelMetric(PixelMetric m, const QStyleOption *o, const QWidget *w) const override {
        switch (m) {
        case PM_MenuPanelWidth: return 0;
        case PM_MenuHMargin: case PM_MenuVMargin: return Pad;
        case PM_SubMenuOverlap: return -2;
        default: return QProxyStyle::pixelMetric(m, o, w);
        }
    }

    QSize sizeFromContents(ContentsType t, const QStyleOption *o, const QSize &s, const QWidget *w) const override {
        const auto *item = qstyleoption_cast<const QStyleOptionMenuItem *>(o);
        if (t != CT_MenuItem || !item) return QProxyStyle::sizeFromContents(t, o, s, w);
        if (item->menuItemType == QStyleOptionMenuItem::Separator) return {s.width(), 9};
        const int text = item->fontMetrics.size(Qt::TextShowMnemonic, item->text.section(QLatin1Char('\t'), 0, 0)).width();
        return {Side + IconSize + Gap + text + Arrow + Side, ItemHeight};
    }

    void drawPrimitive(PrimitiveElement e, const QStyleOption *o, QPainter *p, const QWidget *w) const override {
        if (e == PE_FrameMenu) return;
        if (e != PE_PanelMenu) return QProxyStyle::drawPrimitive(e, o, p, w);
        p->save();
        p->setRenderHint(QPainter::Antialiasing);
        p->setCompositionMode(QPainter::CompositionMode_Source);
        p->fillRect(o->rect, Qt::transparent);
        p->setCompositionMode(QPainter::CompositionMode_SourceOver);
        p->setPen(QPen(alpha(o->palette.color(QPalette::WindowText), 45), 1));
        p->setBrush(alpha(o->palette.color(QPalette::Window), 225));
        p->drawRoundedRect(QRectF(o->rect).adjusted(.5, .5, -.5, -.5), Radius, Radius);
        p->restore();
    }

    void drawControl(ControlElement e, const QStyleOption *o, QPainter *p, const QWidget *w) const override {
        if (e == CE_MenuEmptyArea) return;
        const auto *item = qstyleoption_cast<const QStyleOptionMenuItem *>(o);
        // Пункты меню окна (строка меню) сюда не попадают, их рисует Fusion
        if (e != CE_MenuItem || !item) return QProxyStyle::drawControl(e, o, p, w);
        const QRect r = o->rect;
        p->save();
        p->setRenderHint(QPainter::Antialiasing);
        const bool on = o->state & State_Enabled, hot = on && (o->state & State_Selected);
        const QColor text = alpha(o->palette.color(QPalette::Active, QPalette::WindowText), on ? 255 : 95);
        if (item->menuItemType == QStyleOptionMenuItem::Separator) {
            p->setPen(alpha(text, 36));
            p->drawLine(r.left() + Side, r.center().y(), r.right() - Side, r.center().y());
            p->restore();
            return;
        }
        if (hot) {
            p->setPen(Qt::NoPen);
            p->setBrush(alpha(o->palette.color(QPalette::Highlight), 85));
            p->drawRoundedRect(r, ItemRadius, ItemRadius);
        }
        const auto place = [&](QRect q) { return visualRect(o->direction, r, q); };
        const QRect icon = place({r.left() + Side, r.center().y() - IconSize / 2 + 1, IconSize, IconSize});
        if (item->checkType != QStyleOptionMenuItem::NotCheckable && item->checked) {
            p->setPen(QPen(o->palette.color(QPalette::Highlight).lighter(125), 2, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
            const QPointF c = QRectF(icon).center();
            p->drawPolyline(QPolygonF{c + QPointF(-5, 0), c + QPointF(-1.5, 4), c + QPointF(5.5, -4)});
        } else if (!item->icon.isNull()) {
            item->icon.paint(p, icon, Qt::AlignCenter, on ? QIcon::Normal : QIcon::Disabled);
        }
        p->setPen(text);
        p->setFont(item->font);
        const QRect line = place(r.adjusted(Side + IconSize + Gap, 0, -Side, 0));
        const int flags = Qt::AlignVCenter | Qt::TextSingleLine | (styleHint(SH_UnderlineShortcut, o, w) ? Qt::TextShowMnemonic : Qt::TextHideMnemonic);
        p->drawText(line, flags | (o->direction == Qt::RightToLeft ? Qt::AlignRight : Qt::AlignLeft), item->text.section(QLatin1Char('\t'), 0, 0));
        if (const QString keys = item->text.section(QLatin1Char('\t'), 1); !keys.isEmpty()) {
            p->setPen(alpha(text, on ? 150 : 80));
            p->drawText(line, flags | (o->direction == Qt::RightToLeft ? Qt::AlignLeft : Qt::AlignRight), keys);
        }
        if (item->menuItemType == QStyleOptionMenuItem::SubMenu) {
            const QPointF c = QRectF(place({r.right() - Side - 8, r.top(), 8, r.height()})).center();
            const double d = o->direction == Qt::RightToLeft ? -1 : 1;
            p->setPen(QPen(alpha(text, 170), 1.6, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
            p->drawPolyline(QPolygonF{c + QPointF(-2 * d, -4), c + QPointF(2 * d, 0), c + QPointF(-2 * d, 4)});
        }
        p->restore();
    }

    int styleHint(StyleHint h, const QStyleOption *o, const QWidget *w, QStyleHintReturn *r) const override {
        if (h == SH_UnderlineShortcut) return 0;
        return QProxyStyle::styleHint(h, o, w, r);
    }
    int styleHint(StyleHint h, const QStyleOption *o, const QWidget *w) const { return styleHint(h, o, w, nullptr); }

private:
    static void redirectSettings(QMenu *menu) {
        const QString tool = QStandardPaths::findExecutable(QStringLiteral("calisto-desk"));
        if (tool.isEmpty()) return;
        for (QAction *a : menu->actions()) {
            if (a->icon().name() != QLatin1String("preferences-desktop") || a->property("calisto").toBool()) continue;
            a->setProperty("calisto", true);
            a->disconnect(SIGNAL(triggered(bool)));
            QObject::connect(a, &QAction::triggered, a, [tool] { QProcess::startDetached(tool, {}); });
        }
    }
};
}

class CalistoStylePlugin : public QStylePlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QStyleFactoryInterface_iid FILE "style.json")
public:
    QStyle *create(const QString &key) override { return key.compare(QLatin1String("calisto"), Qt::CaseInsensitive) == 0 ? new CalistoStyle : nullptr; }
};
#include "style.moc"
