// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

#include "texthandler.h"

#include <QDebug>
#include <QUrl>

#include <Quotient/events/roommessageevent.h>

#include <cmark.h>

#include <Kirigami/Platform/PlatformTheme>

#include "block.h"
#include "blocktype.h"
#include "models/customemojimodel.h"
#include "utils.h"

using namespace Qt::StringLiterals;

static const QStringList allowedTags = {
    u"font"_s,  u"del"_s,   u"h1"_s,    u"h2"_s, u"h3"_s, u"h4"_s, u"h5"_s,      u"h6"_s,  u"blockquote"_s, u"p"_s,    u"a"_s,       u"ul"_s,     u"ol"_s,
    u"sup"_s,   u"sub"_s,   u"li"_s,    u"b"_s,  u"i"_s,  u"u"_s,  u"strong"_s,  u"em"_s,  u"strike"_s,     u"code"_s, u"hr"_s,      u"br"_s,     u"div"_s,
    u"table"_s, u"thead"_s, u"tbody"_s, u"tr"_s, u"th"_s, u"td"_s, u"caption"_s, u"pre"_s, u"span"_s,       u"img"_s,  u"details"_s, u"summary"_s};
static const QHash<QString, QStringList> allowedAttributes = {{u"font"_s, {u"data-mx-bg-color"_s, u"data-mx-color"_s, u"color"_s}},
                                                              {u"span"_s, {u"data-mx-bg-color"_s, u"data-mx-color"_s, u"data-mx-spoiler"_s}},
                                                              {u"a"_s, {u"name"_s, u"target"_s, u"href"_s}},
                                                              {u"img"_s, {u"style"_s, u"width"_s, u"height"_s, u"alt"_s, u"title"_s, u"src"_s}},
                                                              {u"ol"_s, {u"start"_s}},
                                                              {u"code"_s, {u"class"_s}}};
static const QStringList allowedLinkSchemes = {u"https"_s, u"http"_s, u"ftp"_s, u"mailto"_s, u"magnet"_s};
static const QStringList blockTags = {u"blockquote"_s, u"p"_s, u"ul"_s, u"ol"_s, u"div"_s, u"table"_s, u"pre"_s};

static const auto customEmojiStyle = u"vertical-align:bottom"_s;

void TextHandler::setData(const QString &string)
{
    m_data = string;
    m_pos = 0;
}

void TextHandler::markdownToHtml(QString &string)
{
    string = fixupUnderlineSyntax(string);
    escapeURLs(string);
    string = cmarkdownToHtml(string);
    string = customMarkdownToHtml(string);
}

void TextHandler::cleanParas(QString &string)
{
    if (string.count("<p>"_L1) == 1 && string.count("</p>"_L1) == 1 && string.startsWith("<p>"_L1) && string.endsWith("</p>"_L1)) {
        string.remove("<p>"_L1);
        string.remove("</p>"_L1);
    }
}

void TextHandler::cleanHtml(QString &string)
{
    string.remove(TextRegex::removeHead);
    qsizetype pos = 0;
    auto nextToken = QString();
    auto nextTokenType = Text;
    nextTokenType = getNextTokenType(string, pos, nextToken, nextTokenType);

    // Strip any disallowed tags/attributes.
    QString outputString;
    while (pos < string.length()) {
        nextToken = next(string, nextTokenType, pos);

        QString nextTokenBuffer = nextToken;
        switch (nextTokenType) {
        case Text:
            nextTokenBuffer = escapeHtml(nextTokenBuffer);
            nextTokenBuffer = CustomEmojiModel::instance().preprocessText(nextTokenBuffer);
            break;
        case TextCode:
            nextTokenBuffer = escapeHtml(nextTokenBuffer);
            break;
        case Tag: {
            const auto tagType = getTagType(nextToken);
            if (!isAllowedTag(tagType)) {
                nextTokenBuffer = QString();
            }
            nextTokenBuffer = cleanAttributes(getTagType(nextToken), nextTokenBuffer, true);
        }
        default:
            break;
        }

        outputString.append(nextTokenBuffer);

        nextTokenType = getNextTokenType(string, pos, nextToken, nextTokenType);
    }
    string = outputString.trimmed();
}

QString TextHandler::handleSendText() const
{
    auto outputString = m_data;
    markdownToHtml(outputString);
    cleanHtml(outputString);
    cleanParas(outputString);

    return outputString;
}

QString TextHandler::handleReceiveRichText(Qt::TextFormat inputFormat,
                                           const NeoChatRoom *room,
                                           const Quotient::RoomEvent *event,
                                           bool stripNewlines,
                                           bool isEdited,
                                           bool spoilerRevealed)
{
    m_pos = 0;
    m_dataBuffer = m_data;

    // Strip mx-reply if present.
    m_dataBuffer.remove(TextRegex::removeRichReply);

    // For plain text, convert links, escape html and convert line brakes.
    if (inputFormat == Qt::PlainText) {
        m_dataBuffer = escapeHtml(m_dataBuffer);
        m_dataBuffer.replace(u'\n', u"<br>"_s);
    }

    // Linkify any plain text urls
    m_dataBuffer = linkifyUrls(m_dataBuffer);

    // Apply user style
    m_dataBuffer.replace(TextRegex::userPill, uR"(<b>\1</b>)"_s);

    // Strip any disallowed tags/attributes.
    QString outputString;
    m_nextTokenType = getNextTokenType(m_dataBuffer, m_pos, m_nextToken, m_nextTokenType);
    while (m_pos < m_dataBuffer.length()) {
        m_nextToken = next(m_dataBuffer, m_nextTokenType, m_pos);

        QString nextTokenBuffer = m_nextToken;
        if (m_nextTokenType == Type::Text || m_nextTokenType == Type::TextCode) {
            nextTokenBuffer = escapeHtml(nextTokenBuffer);
        } else if (m_nextTokenType == Type::Tag) {
            if (!isAllowedTag(getTagType(m_nextToken))) {
                nextTokenBuffer = QString();
            } else if ((getTagType(m_nextToken) == u"br"_s && stripNewlines)) {
                nextTokenBuffer = u' ';
            }
            const auto &tagType = getTagType(m_nextToken);
            nextTokenBuffer = cleanAttributes(tagType, nextTokenBuffer, false);
            nextTokenBuffer = addStyleToText(tagType, nextTokenBuffer, spoilerRevealed);
        }

        outputString.append(nextTokenBuffer);

        m_nextTokenType = getNextTokenType(m_dataBuffer, m_pos, m_nextToken, m_nextTokenType);
    }

    // Make all media URLs resolvable.
    if (room && event) {
        QRegularExpressionMatchIterator i = TextRegex::mxcImage.globalMatch(outputString);
        while (i.hasNext()) {
            const QRegularExpressionMatch match = i.next();
            const QUrl mediaUrl = room->makeMediaUrl(event->id(), QUrl(u"mxc://"_s + match.captured(2) + u'/' + match.captured(3)));

            QStringList extraAttributes = match.captured(4).split(QChar::Space);
            QString title;
            for (const auto &attribute : extraAttributes) {
                if (attribute.startsWith(u"title="_s)) {
                    // Chop off the beginning and end of the attribute, only grabbing what's between the quotation marks
                    title = attribute.sliced(7, attribute.length() - 8);
                }
            }

            // If the image does not have an explicit width, but has a vertical-align it's most likely an emoticon.
            // We must do some pre-processing for it to show up nicely in and around text.
            if (match.captured(1).contains(u"data-mx-emoticon"_s)) {
                // Align it properly
                extraAttributes.append(u"style=\"%1\""_s.arg(customEmojiStyle));
            }

            if (title.isEmpty()) {
                outputString.replace(match.captured(0),
                                     u"<img "_s + match.captured(1) + u"src=\""_s + mediaUrl.toString() + u'"' + extraAttributes.join(QChar::Space) + u'>');
            } else {
                outputString.replace(match.captured(0),
                                     u"<a href=\"title://"_s + title + u"\"><img "_s + match.captured(1) + u"src=\""_s + mediaUrl.toString() + u'"'
                                         + extraAttributes.join(QChar::Space) + u"></a>"_s);
            }
        }
    }

    if (isEdited) {
        if (outputString.endsWith(u"</p>"_s)) {
            outputString.insert(outputString.length() - 4, editString());
        } else if (outputString.endsWith(u"</pre>"_s) || outputString.endsWith(u"</blockquote>"_s) || outputString.endsWith(u"</table>"_s)
                   || outputString.endsWith(u"</ol>"_s) || outputString.endsWith(u"</ul>"_s)) {
            outputString.append(u"<p>%1</p>"_s.arg(editString()));
        } else {
            outputString.append(editString());
        }
    }

    /**
     * Replace <del> with <s>
     * Note: <s> is still not a valid tag for the message from the server. We
     * convert as that is what is needed for Qt::RichText.
     */
    outputString.replace(TextRegex::strikethrough, u"<s>\\1</s>"_s);

    cleanParas(outputString);

    return outputString;
}

QString TextHandler::handleReceivePlainText(Qt::TextFormat inputFormat, const bool &stripNewlines)
{
    m_pos = 0;
    m_dataBuffer = m_data;

    // Strip mx-reply if present.
    m_dataBuffer.remove(TextRegex::removeRichReply);

    // Escaping then unescaping allows < and > to be maintained in a plain text string
    // otherwise markdownToHTML will strip what it thinks is a bad html tag entirely.
    if (inputFormat == Qt::PlainText) {
        m_dataBuffer = escapeHtml(m_dataBuffer);
    }

    /**
     * This seems counterproductive but by converting any markup which could
     * arrive (e.g. in a caption body) it can then be stripped by the same code.
     */
    m_dataBuffer = cmarkdownToHtml(m_dataBuffer);
    // This is how \n is converted and for plain text we need it to just be <br>
    // to prevent extra newlines being inserted.
    m_dataBuffer.replace(u"<br />\n"_s, u"<br>"_s);

    if (stripNewlines) {
        m_dataBuffer.replace(u"<br>\n"_s, u" "_s);
        m_dataBuffer.replace(u"<br>"_s, u" "_s);
        m_dataBuffer.replace(u"<br />\n"_s, u" "_s);
        m_dataBuffer.replace(u"<br />"_s, u" "_s);
        m_dataBuffer.replace(u'\n', u" "_s);
        m_dataBuffer.replace(u'\u2028', u" "_s);
    }

    // Strip all tags/attributes except code blocks which will be escaped.
    QString outputString;
    m_nextTokenType = getNextTokenType(m_dataBuffer, m_pos, m_nextToken, m_nextTokenType);
    while (m_pos < m_dataBuffer.length()) {
        m_nextToken = next(m_dataBuffer, m_nextTokenType, m_pos);

        QString nextTokenBuffer = m_nextToken;
        if (m_nextTokenType == Type::TextCode) {
            nextTokenBuffer = unescapeHtml(nextTokenBuffer);
        } else if (m_nextTokenType == Type::Tag) {
            if (getTagType(m_nextToken) == u"br"_s && !stripNewlines) {
                nextTokenBuffer = u'\n';
            } else {
                nextTokenBuffer = QString();
            }
        }

        outputString.append(nextTokenBuffer);

        m_nextTokenType = getNextTokenType(m_dataBuffer, m_pos, m_nextToken, m_nextTokenType);
    }

    // Escaping then unescaping allows < and > to be maintained in a plain text string
    // otherwise markdownToHTML will strip what it thinks is a bad html tag entirely.
    outputString = unescapeHtml(outputString);

    outputString = outputString.trimmed();
    return outputString;
}

QString TextHandler::next(const QString &string, Type nextTokenType, qsizetype &pos)
{
    QString searchStr;
    if (nextTokenType == Type::Tag) {
        searchStr = u'>';
    } else if (nextTokenType == Type::TextCode) {
        // Anything between code tags is assumed to be plain text
        searchStr = u"</code>"_s;
    } else {
        searchStr = u'<';
    }

    auto tokenEnd = string.indexOf(searchStr, pos + 1);
    if (tokenEnd == -1) {
        tokenEnd = string.length();
    }

    const auto &nextToken = string.mid(pos, tokenEnd - pos + (nextTokenType == Type::Tag ? 1 : 0));
    pos = tokenEnd + (nextTokenType == Type::Tag ? 1 : 0);
    return nextToken;
}

TextHandler::Type TextHandler::getNextTokenType(const QString &string, qsizetype currentPos, const QString &currentToken, Type currentTokenType)
{
    if (currentPos >= string.length()) {
        // This is to stop the function accessing an index outside the length of
        // string during the final loop.
        return Type::End;
    }
    if (currentTokenType == Type::Tag && getTagType(currentToken) == u"code"_s && !isCloseTag(currentToken)
        && string.indexOf(u"</code>"_s, currentPos) != currentPos) {
        return Type::TextCode;
    }
    if (string[currentPos] == u'<' && currentPos + 1 < string.length() && string[currentPos + 1] != u' ') {
        return Type::Tag;
    }
    return Type::Text;
}

qsizetype TextHandler::nextBlockPos(const QString &string)
{
    if (string.isEmpty()) {
        return -1;
    }

    const auto nextTokenType = TextHandler::getNextTokenType(string, 0, {}, Text);
    // If there is no tag at the start we need to handle potentially having some
    // text with no <p> tag.
    if (nextTokenType == Text) {
        qsizetype pos = 0;
        while (pos < string.size()) {
            pos = string.indexOf(u'<', pos);
            if (pos == -1) {
                pos = string.size();
            } else {
                const auto tagType = getTagType(string.mid(pos, string.indexOf(u'>', pos) - pos));
                if (blockTags.contains(tagType)) {
                    return pos;
                }
            }
            pos++;
        }
        return string.size();
    }

    const auto tagEndPos = string.indexOf(u'>');
    const auto tag = string.first(tagEndPos + 1);
    const auto tagType = getTagType(tag);
    // If the start tag is not a block tag there can be only 1 block.
    if (!blockTags.contains(tagType)) {
        return string.size();
    }

    const auto closeTag = u"</%1>"_s.arg(tagType);
    auto closeTagPos = string.indexOf(closeTag);
    // If the close tag can't be found assume malformed html and process as single block.
    if (closeTagPos == -1) {
        return string.size();
    }

    // Handle nested lists
    if (tagType == u"ul"_s || tagType == u"ol"_s) {
        auto nestContinue = true;
        while (nestContinue) {
            const auto nextOpenTagPos = string.indexOf(tag, closeTagPos + closeTag.size());
            const auto nextCloseTagPos = string.indexOf(closeTag, closeTagPos + closeTag.size());
            nestContinue = nextCloseTagPos < nextOpenTagPos || (nextCloseTagPos != -1 && nextOpenTagPos == -1);
            if (nestContinue) {
                closeTagPos = nextCloseTagPos;
            }
        }
    }

    return closeTagPos + closeTag.size();
}

Blocks::Block *TextHandler::nextBlock(const QString &string,
                                      const qsizetype nextBlockPos,
                                      const Qt::TextFormat inputFormat,
                                      const NeoChatRoom *room,
                                      const Quotient::RoomEvent *event,
                                      const bool isEdited,
                                      const bool spoilerRevealed,
                                      QObject *parent)
{
    if (string.isEmpty()) {
        return {};
    }

    const auto tagEndPos = string.indexOf(u'>');
    const auto tag = string.first(tagEndPos + 1);
    const auto tagType = getTagType(tag);
    const auto blockType = Blocks::typeForTag(tagType);
    QVariantMap attributes;
    if (blockType == Blocks::Code) {
        attributes = getAttributes(u"code"_s, string.mid(tagEndPos + 1, string.indexOf(u'>', tagEndPos + 1) - tagEndPos));
    }

    auto content = stripBlockTags(string.first(nextBlockPos), tagType);
    setData(content);
    switch (blockType) {
    case Blocks::Code:
        content = unescapeHtml(content);
        break;
    default:
        content = handleReceiveRichText(inputFormat, room, event, false, isEdited, spoilerRevealed);
    }

    if (blockType == Blocks::Code) {
        return new Blocks::CodeBlock(blockType, QTextDocumentFragment::fromPlainText(content), attributes["class"_L1].toString(), parent);
    }
    return new Blocks::TextBlock(blockType, QTextDocumentFragment::fromHtml(content), content.contains(u"data-mx-spoiler"_s), parent);
}

QString TextHandler::stripBlockTags(QString string, const QString &tagType)
{
    if (blockTags.contains(tagType) && tagType != u"ol"_s && tagType != u"ul"_s && tagType != u"table"_s && string.startsWith(u"<%1"_s.arg(tagType))) {
        string.remove(0, string.indexOf(u'>') + 1).remove(string.indexOf(u"</%1>"_s.arg(tagType)), string.size());
    }

    if (string.startsWith(u"\n"_s)) {
        string.remove(0, 1);
    }
    if (string.endsWith(u"\n"_s)) {
        string.remove(string.size() - 1, string.size());
    }
    if (tagType == u"pre"_s) {
        if (string.startsWith(u"<code"_s)) {
            string.remove(0, string.indexOf(u'>') + 1);
            string.remove(string.indexOf(u"</code>"_s), string.size());
        }
        if (string.endsWith(u"\n"_s)) {
            string.remove(string.size() - 1, string.size());
        }
    }
    return string;
}

QString TextHandler::getTagType(const QString &tagToken)
{
    if (tagToken.isEmpty() || tagToken.length() < 2) {
        return {};
    }
    const int tagTypeStart = tagToken[1] == u'/' ? 2 : 1;
    const auto tagTypeEnd = tagToken.indexOf(TextRegex::endTagType, tagTypeStart);
    return tagToken.mid(tagTypeStart, tagTypeEnd - tagTypeStart);
}

bool TextHandler::isCloseTag(const QString &tagToken)
{
    if (tagToken.isEmpty()) {
        return false;
    }
    return tagToken[1] == u'/';
}

QString TextHandler::getAttributeType(const QString &string)
{
    if (!string.contains(u'=')) {
        return string;
    }
    const auto equalsPos = string.indexOf(u'=');
    return string.left(equalsPos);
}

QString TextHandler::getAttributeData(const QString &string, bool stripQuotes)
{
    if (!string.contains(u'=')) {
        return {};
    }
    const auto equalsPos = string.indexOf(u'=');
    auto data = string.right(string.length() - equalsPos - 1);
    if (stripQuotes) {
        data = TextRegex::attributeData.match(data).captured(1);
    }
    return data;
}

bool TextHandler::isAllowedTag(const QString &type)
{
    return allowedTags.contains(type);
}

bool TextHandler::isAllowedAttribute(const QString &tag, const QString &attribute)
{
    return allowedAttributes[tag].contains(attribute);
}

bool TextHandler::isAllowedLink(const QString &link, bool isImg)
{
    const QUrl linkUrl = QUrl(link);

    if (isImg) {
        return !linkUrl.isRelative() && linkUrl.scheme() == u"mxc"_s;
    }
    return !linkUrl.isRelative() && allowedLinkSchemes.contains(linkUrl.scheme());
}

QString TextHandler::cleanAttributes(const QString &tag, const QString &tagString, bool isSend)
{
    if (!tagString.contains(u'<') || !tagString.contains(u'>')) {
        return tagString;
    }

    if (qsizetype nextAttributeIndex = tagString.indexOf(u' ', 1); nextAttributeIndex != -1) {
        QString outputString = tagString.left(nextAttributeIndex);
        nextAttributeIndex += 1;

        while (nextAttributeIndex < tagString.length()) {
            qsizetype nextSpaceIndex = tagString.indexOf(TextRegex::endAttributeType, nextAttributeIndex);
            if (nextSpaceIndex == -1) {
                nextSpaceIndex = tagString.length();
            }
            QString nextAttribute = tagString.mid(nextAttributeIndex, nextSpaceIndex - nextAttributeIndex);

            if (isAllowedAttribute(tag, getAttributeType(nextAttribute))) {
                QString style;
                if (tag == u"img"_s && getAttributeType(nextAttribute) == u"src"_s) {
                    QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    if (isAllowedLink(attributeData, true)) {
                        outputString.append(u' ' + nextAttribute);
                    }
                } else if (tag == u'a' && getAttributeType(nextAttribute) == u"href"_s) {
                    QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    if (isAllowedLink(attributeData)) {
                        outputString.append(u' ' + nextAttribute);
                    }
                } else if (tag == u"code"_s && getAttributeType(nextAttribute) == u"class"_s) {
                    if (getAttributeData(nextAttribute).remove(u'"').startsWith(u"language-"_s)) {
                        outputString.append(u' ' + nextAttribute);
                    }
                } else if (tag == u"img"_s && getAttributeType(nextAttribute) == u"style"_s) {
                    const QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    // Ignore every other style attribute except for our own, which we use to align custom emoticons
                    if (attributeData == customEmojiStyle) {
                        outputString.append(u' ' + nextAttribute);
                    }
                } else if (getAttributeType(nextAttribute) == u"data-mx-color"_s) {
                    QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    attributeData = cleanColorData(attributeData);
                    if (!attributeData.isEmpty() && !isSend) {
                        style.append(u"color: "_s + attributeData + u';');
                    } else if (!attributeData.isEmpty() && isSend) {
                        outputString.append(u' ' + nextAttribute);
                    }
                } else if (getAttributeType(nextAttribute) == u"data-mx-bg-color"_s) {
                    const QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    style.append(u"background-color: "_s + attributeData + u';');
                } else {
                    outputString.append(u' ' + nextAttribute);
                }

                if (!style.isEmpty()) {
                    outputString.append(u" style=\""_s + style + u'"');
                }
            }
            nextAttributeIndex = nextSpaceIndex + 1;
        }

        return outputString + u'>';
    }

    return tagString;
}

QString TextHandler::cleanColorData(const QString &colorDataString)
{
    const auto match = TextRegex::hexColor.match(colorDataString);
    if (!match.hasMatch() && !QColor::isValidColorName(colorDataString)) {
        return {};
    }
    return colorDataString;
}

QString TextHandler::addStyleToText(const QString &tag, QString cleanTagString, bool spoilerRevealed) const
{
    if (cleanTagString.isEmpty() || !cleanTagString.contains(u'<') || !cleanTagString.contains(u'>')) {
        return cleanTagString;
    }
    if (cleanTagString.endsWith(u'>')) {
        cleanTagString.removeLast();
    }

    if (!cleanTagString.startsWith(u"</"_s)) {
        if (tag == u"a"_s) {
            cleanTagString += u" style=\"text-decoration: none;\""_s;
        } else if (tag == u"table"_s) {
            cleanTagString += u" style=\"width: 100%; border-collapse: collapse; border: 1px; border-style: solid;\""_s;
        } else if (tag == u"th"_s || tag == u"td"_s) {
            cleanTagString += u" style=\"border: 1px solid black; padding: 3px;\""_s;
        } else if (tag == u"span"_s && cleanTagString.contains(u"data-mx-spoiler"_s)) {
            const auto theme = dynamic_cast<Kirigami::Platform::PlatformTheme *>(qmlAttachedPropertiesObject<Kirigami::Platform::PlatformTheme>(this, true));
            cleanTagString += u" style=\"color: %1; background: %2;\""_s.arg(spoilerRevealed ? theme->highlightedTextColor().name() : u"transparent"_s,
                                                                             theme->alternateBackgroundColor().name());
        }
    }
    return cleanTagString + u'>';
}

QVariantMap TextHandler::getAttributes(const QString &tag, const QString &tagString)
{
    QVariantMap attributes;

    if (auto nextAttributeIndex = tagString.indexOf(u' ', 1); nextAttributeIndex != -1) {
        nextAttributeIndex += 1;

        while (nextAttributeIndex < tagString.length()) {
            qsizetype nextSpaceIndex = tagString.indexOf(TextRegex::endAttributeType, nextAttributeIndex);
            if (nextSpaceIndex == -1) {
                nextSpaceIndex = tagString.length();
            }

            if (auto nextAttribute = tagString.mid(nextAttributeIndex, nextSpaceIndex - nextAttributeIndex);
                isAllowedAttribute(tag, getAttributeType(nextAttribute))) {
                if (tag == u"img"_s && getAttributeType(nextAttribute) == u"src"_s) {
                    QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    if (isAllowedLink(attributeData, true)) {
                        attributes[getAttributeType(nextAttribute)] = getAttributeData(nextAttribute, true);
                    }
                } else if (tag == u'a' && getAttributeType(nextAttribute) == u"href"_s) {
                    QString attributeData = TextRegex::attributeData.match(getAttributeData(nextAttribute)).captured(1);
                    if (isAllowedLink(attributeData)) {
                        attributes[getAttributeType(nextAttribute)] = getAttributeData(nextAttribute, true);
                    }
                } else if (tag == u"code"_s && getAttributeType(nextAttribute) == u"class"_s) {
                    if (getAttributeData(nextAttribute).remove(u'"').startsWith(u"language-"_s)) {
                        attributes[getAttributeType(nextAttribute)] = convertCodeLanguageString(getAttributeData(nextAttribute, true));
                    }
                } else {
                    attributes[getAttributeType(nextAttribute)] = getAttributeData(nextAttribute, true);
                }
            }
            nextAttributeIndex = nextSpaceIndex + 1;
        }
    }
    return attributes;
}

Blocks::BlockPtrs TextHandler::textComponents(QString string,
                                              Qt::TextFormat inputFormat,
                                              const NeoChatRoom *room,
                                              const Quotient::RoomEvent *event,
                                              bool isEdited,
                                              bool spoilerRevealed,
                                              QObject *parent)
{
    Blocks::BlockPtrs components;

    if (string.trimmed().isEmpty()) {
        components.push_back(
            new Blocks::TextBlock(Blocks::Text, QTextDocumentFragment::fromHtml(i18n("<i>This event does not have any content.</i>")), false, parent));
        return components;
    }

    // Strip mx-reply if present.
    string.remove(TextRegex::removeRichReply);

    while (!string.isEmpty()) {
        const auto nextBlockPos = TextHandler::nextBlockPos(string);
        components.push_back(
            nextBlock(string, nextBlockPos, inputFormat, room, event, nextBlockPos == string.size() ? isEdited : false, spoilerRevealed, parent));
        string.remove(0, nextBlockPos);

        if (string.startsWith(u"\n"_s)) {
            string.remove(0, 1);
        }
        string = string.trimmed();

        if (event != nullptr && room != nullptr) {
            if (auto e = eventCast<const Quotient::RoomMessageEvent>(event); e && e->msgtype() == Quotient::MessageEventType::Emote && components.size() == 1) {
                if (const auto textBlock = dynamic_cast<Blocks::TextBlock *>(components[0])) {
                    auto html = textBlock->item()->initialFragment().toHtml();
                    static const auto startFragment = u"<!--StartFragment-->"_s;
                    html.insert(html.indexOf(startFragment) + startFragment.size(), emoteString(room, event));
                    textBlock->item()->setInitialFragment(QTextDocumentFragment::fromHtml(html));
                } else {
                    components.insert(components.begin(),
                                      new Blocks::TextBlock(Blocks::Text, QTextDocumentFragment::fromHtml(emoteString(room, event)), false, parent));
                }
            }
        }
    }

    if (isEdited && components.back()->type() != Blocks::Text && components.back()->type() != Blocks::Quote) {
        components.push_back(new Blocks::TextBlock(Blocks::Text, QTextDocumentFragment::fromHtml(editString()), false, parent));
    }

    if (components.size() == 1 && components[0]->type() == Blocks::Text) {
        const auto textBlock = dynamic_cast<Blocks::TextBlock *>(components[0]);
        if (textBlock && Utils::isEmoji(textBlock->item()->initialFragment().toRawText())) {
            textBlock->setType(Blocks::Emoji);
        }
    }

    return components;
}

QString TextHandler::cmarkdownToHtml(const QString &markdown)
{
    const auto str = markdown.toUtf8();
    const auto tmpBuf = cmark_markdown_to_html(str.constData(), str.size(), CMARK_OPT_HARDBREAKS | CMARK_OPT_UNSAFE);

    const std::string html(tmpBuf);

    free(tmpBuf);

    auto result = QString::fromStdString(html).trimmed();

    result.replace(u"<!-- raw HTML omitted -->"_s, QString());

    return result;
}

/**
 * TODO: make this more intelligent currently other characters are not escaped
 * especially & as this can conflict with the cmark markdown to html conversion
 * which already escapes characters in code blocks. The < > still need to be handled
 * when the user manually types in the html.
 */
QString TextHandler::escapeHtml(QString stringIn)
{
    stringIn.replace(u'<', u"&lt;"_s);
    stringIn.replace(u'>', u"&gt;"_s);
    return stringIn;
}

QString TextHandler::unescapeHtml(QString stringIn)
{
    // For those situations where brackets in code block get double escaped
    stringIn.replace(u"&amp;lt;"_s, u"<"_s);
    stringIn.replace(u"&amp;gt;"_s, u">"_s);
    stringIn.replace(u"&lt;"_s, u"<"_s);
    stringIn.replace(u"&gt;"_s, u">"_s);
    stringIn.replace(u"&amp;"_s, u"&"_s);
    stringIn.replace(u"&quot;"_s, u"\""_s);
    stringIn.replace(u"&#x27;"_s, u"'"_s);
    stringIn.replace(u"&nbsp;"_s, u" "_s);
    return stringIn;
}

QString TextHandler::linkifyUrls(QString stringIn)
{
    QRegularExpressionMatch match;
    qsizetype start = 0;
    for (qsizetype index = 0; index != -1; index = stringIn.indexOf(TextRegex::mxId, start, &match)) {
        qsizetype skip = 0;
        if (match.captured(0).size() > 0) {
            if (stringIn.left(index).count(u"<code>"_s) == stringIn.left(index).count(u"</code>"_s)) {
                auto replacement = u"<a href=\"https://matrix.to/#/%1\">%1</a>"_s.arg(match.captured(1));
                stringIn = stringIn.replace(index, match.captured(0).size(), replacement);
            } else {
                skip = match.captured().length();
            }
        }
        start = index + skip;
        match = {};
    }
    start = 0;
    match = {};
    for (qsizetype index = 0; index != -1; index = stringIn.indexOf(TextRegex::plainUrl, start, &match)) {
        qsizetype skip = 0;
        if (match.captured(0).size() > 0) {
            if (stringIn.left(index).count(u"<code>"_s) == stringIn.left(index).count(u"</code>"_s)) {
                auto replacement = u"<a href=\"%1\">%1</a>"_s.arg(match.captured(1));
                stringIn = stringIn.replace(index, match.captured(0).size(), replacement);
                skip = replacement.length();
            } else {
                skip = match.captured().length();
            }
        }
        start = index + skip;
        match = {};
    }
    start = 0;
    match = {};
    for (qsizetype index = 0; index != -1; index = stringIn.indexOf(TextRegex::emailAddress, start, &match)) {
        qsizetype skip = 0;
        if (match.captured(0).size() > 0) {
            if (stringIn.left(index).count(u"<code>"_s) == stringIn.left(index).count(u"</code>"_s)) {
                auto replacement = u"<a href=\"mailto:%1\">%1</a>"_s.arg(match.captured(2));
                stringIn = stringIn.replace(index, match.captured(0).size(), replacement);
                skip = replacement.length();
            } else {
                skip = match.captured().length();
            }
        }
        start = index + skip;
        match = {};
    }

    return stringIn;
}

QString TextHandler::customMarkdownToHtml(const QString &stringIn)
{
    QString buffer = stringIn;

    // spoilers
    processWithinHtml(buffer, u"||"_s, u"<span data-mx-spoiler>"_s, u"</span>"_s);

    // strikethrough
    processWithinHtml(buffer, u"~~"_s, u"<del>"_s, u"</del>"_s);

    return buffer;
}

QString TextHandler::fixupUnderlineSyntax(const QString &stringIn)
{
    QString buffer = stringIn;

    // NOTE: This syntax may seem odd, but it's because the output from Qt's Markdown writer uses a single _ for underlining (???)
    // So we have to be consistent with that.
    processWithinMarkdown(buffer, u"_"_s, u"<u>"_s, u"</u>"_s);

    return buffer;
}

void TextHandler::processWithinHtml(QString &buffer, const QString &syntax, const QString &beginTag, const QString &endTag)
{
    qsizetype beginCodeBlockTag = buffer.indexOf(u"<code>"_s);
    qsizetype endCodeBlockTag = buffer.indexOf(u"</code>"_s, beginCodeBlockTag + 1);
    qsizetype beginLinkBlockTag = buffer.indexOf(u"<a href"_s);
    qsizetype endLinkBlockTag = buffer.indexOf(u"</a>"_s, beginCodeBlockTag + 1);
    QRegularExpressionMatch plainLinkMatch;
    qsizetype plainLinkIndex = buffer.indexOf(TextRegex::plainUrl, 0, &plainLinkMatch);

    // Index to search from
    qsizetype lastPos = 0;
    while (true) {
        const qsizetype pos = buffer.indexOf(syntax, lastPos);
        if (pos == -1) {
            break;
        }

        // If we're inside a code block, ignore and move the search past this code block
        const bool validCodeBlock = beginCodeBlockTag != -1 && endCodeBlockTag != -1;
        if (validCodeBlock && pos > beginCodeBlockTag && pos < endCodeBlockTag) {
            lastPos = endCodeBlockTag + 7;

            // since we moved past this code block, make sure to update the indices for the next one
            beginCodeBlockTag = buffer.indexOf(u"<code>"_s, lastPos + 1);
            endCodeBlockTag = buffer.indexOf(u"</code>"_s, beginCodeBlockTag + 1);

            continue;
        }
        const bool validLinkBlock = beginLinkBlockTag != -1 && endLinkBlockTag != -1;
        if (validLinkBlock && pos > beginLinkBlockTag && pos < endLinkBlockTag) {
            lastPos = endLinkBlockTag + 4;

            beginLinkBlockTag = buffer.indexOf(u"<a href"_s, lastPos + 1);
            endLinkBlockTag = buffer.indexOf(u"</a>"_s, beginLinkBlockTag + 1);

            continue;
        }
        if (plainLinkIndex != -1 && pos > plainLinkIndex && pos < plainLinkIndex + plainLinkMatch.capturedLength()) {
            lastPos = plainLinkIndex + plainLinkMatch.capturedLength();

            plainLinkIndex = buffer.indexOf(TextRegex::plainUrl, lastPos, &plainLinkMatch);
            continue;
        }

        const auto findNextPos = [&pos, &buffer, &syntax] {
            return buffer.indexOf(syntax, pos + 1);
        };

        // Find the next valid closing character
        qsizetype nextPos = findNextPos();
        if (nextPos == -1) {
            break;
        }

        // Replace the beginning syntax
        buffer.replace(pos, syntax.length(), beginTag);

        // Update positions and re-search since the underlying text buffer changed
        nextPos = findNextPos();

        // Now replace the end syntax
        buffer.replace(nextPos, syntax.length(), endTag);

        // If we have begun checking spoilers past our current code block, make sure we're in the next one (if it exists)
        if (nextPos > endCodeBlockTag) {
            beginCodeBlockTag = buffer.indexOf(u"<code>"_s, nextPos + 1);
            endCodeBlockTag = buffer.indexOf(u"</code>"_s, beginCodeBlockTag + 1);
        }

        // Move the search pointer past this point.
        // Not technically needed in most cases since we replaced the original tag, but needed for code blocks
        // which still have the characters.
        lastPos = nextPos + syntax.length();
    }
}

void TextHandler::processWithinMarkdown(QString &buffer, const QString &syntax, const QString &beginTag, const QString &endTag)
{
    qsizetype beginCodeBlockTag = buffer.indexOf(u"`"_s);
    qsizetype endCodeBlockTag = buffer.indexOf(u"`"_s, beginCodeBlockTag + 1);
    QRegularExpressionMatch plainLinkMatch;
    qsizetype plainLinkIndex = buffer.indexOf(TextRegex::plainUrl, 0, &plainLinkMatch);

    // Index to search from
    qsizetype lastPos = 0;
    while (true) {
        const qsizetype pos = buffer.indexOf(syntax, lastPos);
        if (pos == -1) {
            break;
        }

        // If we're inside a code block, ignore and move the search past this code block
        const bool validCodeBlock = beginCodeBlockTag != -1 && endCodeBlockTag != -1;
        if (validCodeBlock && pos > beginCodeBlockTag && pos < endCodeBlockTag) {
            lastPos = endCodeBlockTag + 2;

            // since we moved past this code block, make sure to update the indices for the next one
            beginCodeBlockTag = buffer.indexOf(u"`"_s, lastPos + 1);
            endCodeBlockTag = buffer.indexOf(u"`"_s, beginCodeBlockTag + 1);

            continue;
        }
        if (plainLinkIndex != -1 && pos > plainLinkIndex && pos < plainLinkIndex + plainLinkMatch.capturedLength()) {
            lastPos = plainLinkIndex + plainLinkMatch.capturedLength();

            plainLinkIndex = buffer.indexOf(TextRegex::plainUrl, lastPos, &plainLinkMatch);
            continue;
        }

        const auto findNextPos = [&pos, &buffer, &syntax] {
            qsizetype nextPos;

            qsizetype nextSearchPos = pos + 1;
            while (true) {
                nextPos = buffer.indexOf(syntax, nextSearchPos);
                if (nextPos == -1) {
                    break;
                }

                if (nextPos + 1 < buffer.length()) {
                    // Don't allow anything but spacing characters or symbols (which could be used for markdown syntax like strikethroughs)
                    if (!buffer[nextPos + 1].isSpace() && !buffer[nextPos + 1].isSymbol()) {
                        nextSearchPos = nextPos + 1;
                        continue; // Keep searching
                    }
                }

                break;
            }

            return nextPos;
        };

        // Find the next valid closing character
        qsizetype nextPos = findNextPos();
        if (nextPos == -1) {
            break;
        }

        // Replace the beginning syntax
        buffer.replace(pos, syntax.length(), beginTag);

        // Update positions and re-search since the underlying text buffer changed
        nextPos = findNextPos();

        // Now replace the end syntax
        buffer.replace(nextPos, syntax.length(), endTag);

        // If we have begun checking spoilers past our current code block, make sure we're in the next one (if it exists)
        if (nextPos > endCodeBlockTag) {
            beginCodeBlockTag = buffer.indexOf(u"`"_s, nextPos + 1);
            endCodeBlockTag = buffer.indexOf(u"`"_s, beginCodeBlockTag + 1);
        }

        // Move the search pointer past this point.
        // Not technically needed in most cases since we replaced the original tag, but needed for code blocks
        // which still have the characters.
        lastPos = nextPos + syntax.length();
    }
}

void TextHandler::escapeURLs(QString &stringIn)
{
    // Some URLs get mangled by CMark such as
    // https://bugs.kde.org/buglist.cgi?bug_status=__open__&component=general&list_id=3150863&product=plasma-systemmonitor because of the __ that turns into
    // <strong>. We can avoid this by escaping it ourselves before giving it to CMark.

    QRegularExpressionMatch match;
    qsizetype start = 0;
    for (qsizetype index = 0; index != -1; index = stringIn.indexOf(TextRegex::url, start, &match)) {
        qsizetype skip = 0;
        if (match.captured(0).size() > 0) {
            QString replacement = match.captured(0);
            replacement.replace(QLatin1String("__"), QLatin1String("\\_\\_"));

            stringIn = stringIn.replace(index, match.captured(0).size(), replacement);
            skip += match.capturedLength(0);
        }
        start = index + skip;
        match = {};
    }
}

QString TextHandler::editString() const
{
    const auto theme = dynamic_cast<Kirigami::Platform::PlatformTheme *>(qmlAttachedPropertiesObject<Kirigami::Platform::PlatformTheme>(this, true));

    QString editTextColor;
    if (theme != nullptr) {
        editTextColor = theme->disabledTextColor().name();
    } else {
        editTextColor = u"#000000"_s;
    }
    return u" <span style=\"color:"_s + editTextColor + u"\">(edited)</span>"_s;
}

QString TextHandler::emoteString(const NeoChatRoom *room, const Quotient::RoomEvent *event)
{
    if (room == nullptr || event == nullptr) {
        return {};
    }

    const auto e = eventCast<const Quotient::RoomMessageEvent>(event);
    const auto author = room->member(e->senderId());
    return u"* <a href=\"https://matrix.to/#/"_s + e->senderId() + u"\" style=\"color:"_s + author.color().name() + u"\">"_s + author.htmlSafeDisplayName()
        + u"</a> "_s;
}

QString TextHandler::convertCodeLanguageString(const QString &languageString)
{
    const auto equalsPos = languageString.indexOf(u'-');
    return languageString.right(languageString.length() - equalsPos - 1);
}

QString TextHandler::updateSpoilerText(const QObject *object, QString string, bool spoilerRevealed)
{
    auto it = QRegularExpression(u"<span[^>]*style=\"[^>]*color:\\s*(.*?);[^>]*background-color:\\s*(.*?);[^>]*\">"_s).globalMatch(string);
    const auto theme = dynamic_cast<Kirigami::Platform::PlatformTheme *>(qmlAttachedPropertiesObject<Kirigami::Platform::PlatformTheme>(object, true));
    qsizetype offset = 0;
    while (it.hasNext()) {
        const QRegularExpressionMatch match = it.next();
        const auto newColor = spoilerRevealed ? theme->textColor().name() : u"transparent"_s;
        string.replace(match.capturedStart(2) + offset, match.capturedLength(2), theme->alternateBackgroundColor().name());
        string.replace(match.capturedStart(1) + offset, match.capturedLength(1), newColor);
        offset = newColor.length() - match.capturedLength(1);
    }
    return string;
}

QString TextHandler::stripMatrixLinks(QString string)
{
    auto it = TextRegex::matrixLink.globalMatch(string);
    qsizetype offset = 0;
    while (it.hasNext()) {
        const QRegularExpressionMatch match = it.next();

        QString linkDisplayText = match.captured(1);
        // Remove escaping (seen in room links, I guess because they start with a '#' character?)
        if (linkDisplayText.startsWith(u"\\"_s)) {
            linkDisplayText.remove(0, 1);
        }

        // Replace the matching Markdown link with its textual representation
        string.replace(match.capturedStart(0) + offset, match.capturedLength(0), linkDisplayText);
        offset += linkDisplayText.length() - match.capturedLength(0);
    }
    return string;
}

QString TextHandler::unescapeBackslashes(QString text)
{
    text.replace(u"\\!"_s, u"!"_s);
    text.replace(u"\\\\"_s, u"\\"_s);
    return text;
}

#include "moc_texthandler.cpp"
